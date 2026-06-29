const express = require('express');
const http    = require('http');
const mysql   = require('mysql2/promise');
const cors    = require('cors');

const app = express();
app.use(cors());

const pool = mysql.createPool({
  host:             process.env.DB_HOST     || 'mariadb',
  user:             process.env.DB_ROOT_USER || 'root',
  password:         process.env.DB_ROOT_PASSWORD,
  database:         process.env.DB_NAME     || 'crm_lab',
  waitForConnections: true,
  connectionLimit:  50,
});

// Per-endpoint cache (1 hour TTL)
const caches = {};
const TTL    = 60 * 60 * 1000;

function getCache(key)       { const c = caches[key]; return c && Date.now() - c.time < TTL ? c.data : null; }
function setCache(key, data) { caches[key] = { data, time: Date.now() }; }

// Agent filter helpers — A/B/C split by member_id % 10 (A≈50%, B≈30%, C≈20%)
function agentFilter(agent, alias = '') {
  const col = alias ? `${alias}.member_id` : 'member_id';
  if (agent === 'A') return `AND (${col} % 10) IN (0,1,2,3,4)`;
  if (agent === 'B') return `AND (${col} % 10) IN (5,6,7)`;
  if (agent === 'C') return `AND (${col} % 10) IN (8,9)`;
  return '';
}
function agentSuffix(agent) { return ['A', 'B', 'C'].includes(agent) ? `_${agent}` : ''; }

// ── Health ────────────────────────────────────────────────────────────────────
app.get('/api/health', (_req, res) => res.json({ status: 'ok' }));
app.get('/health',     (_req, res) => res.json({ status: 'ok' }));

// ── RACE ──────────────────────────────────────────────────────────────────────
app.get('/api/race', async (req, res) => {
  try {
    const fresh = req.query.refresh === '1';
    const hit   = getCache('race');
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [
      [reachRows], [channelRows], [yearlyRows],
      [actRows],   [monthlyRows],
      [convertRows], [engageRows], [tierRows],
    ] = await Promise.all([

      pool.execute(`SELECT COUNT(*) AS total_members, COUNT(DISTINCT shop_id) AS total_shops FROM member`),

      pool.execute(`
        SELECT
          SUM(CASE WHEN member_linetoken   IS NOT NULL THEN 1 ELSE 0 END) AS via_line,
          SUM(CASE WHEN member_facebook_id IS NOT NULL THEN 1 ELSE 0 END) AS via_facebook
        FROM member
      `),

      pool.execute(`
        SELECT YEAR(member_dateregister) AS year, COUNT(*) AS members
        FROM member WHERE member_dateregister IS NOT NULL
        GROUP BY year ORDER BY year
      `),

      pool.execute(`
        SELECT
          (SELECT COUNT(DISTINCT member_id) FROM pointhistory WHERE pointhistory_type IN ('add','New member')) AS members_acted,
          (SELECT COUNT(*)                  FROM pointhistory WHERE pointhistory_type = 'add')                 AS earn_events,
          (SELECT COUNT(DISTINCT member_id) FROM pointhistory WHERE pointhistory_type = 'add')                AS unique_earners,
          (SELECT COUNT(*)                  FROM promotionrecieve)                                             AS promo_redemptions,
          (SELECT COUNT(DISTINCT member_id) FROM promotionrecieve)                                             AS unique_redeemers,
          (SELECT COUNT(*)                  FROM couponrecieve)                                                AS coupon_uses,
          (SELECT COUNT(DISTINCT member_id) FROM couponrecieve)                                                AS unique_coupon_users
      `),

      pool.execute(`
        SELECT DATE_FORMAT(member_dateregister,'%Y-%m') AS month, COUNT(*) AS members
        FROM member WHERE member_dateregister >= '2023-01-01'
        GROUP BY month ORDER BY month
      `),

      pool.execute(`
        SELECT
          (SELECT COUNT(DISTINCT member_id) FROM pointhistory WHERE pointhistory_type = 'use') AS spent_members,
          (SELECT COUNT(*)                  FROM pointhistory WHERE pointhistory_type = 'use') AS spend_events,
          (SELECT COUNT(DISTINCT member_id) FROM topupmoney WHERE topupmoney_notcancel != 'Y' OR topupmoney_notcancel IS NULL) AS paid_members,
          (SELECT COUNT(*)                  FROM topupmoney WHERE topupmoney_notcancel != 'Y' OR topupmoney_notcancel IS NULL) AS topup_transactions,
          (SELECT ROUND(AVG(topupmoney_amount),0) FROM topupmoney WHERE topupmoney_notcancel != 'Y' OR topupmoney_notcancel IS NULL) AS avg_topup
      `),

      pool.execute(`
        SELECT
          (SELECT COUNT(*) FROM member WHERE member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) AS active_90d,
          (SELECT COUNT(*) FROM (SELECT member_id FROM pointhistory WHERE pointhistory_type='add' GROUP BY member_id HAVING COUNT(*)>=3) t) AS repeat_earners
      `),

      pool.execute(`
        SELECT g.membergroup_name AS name, COUNT(*) AS members
        FROM memberingroup mg
        JOIN membergroup g ON mg.membergroup_id = g.membergroup_id
        GROUP BY g.membergroup_name ORDER BY members DESC LIMIT 8
      `),
    ]);

    const data = {
      reach:   { ...reachRows[0],  ...channelRows[0], yearly:  yearlyRows  },
      act:     { ...actRows[0],                        monthly: monthlyRows },
      convert: convertRows[0],
      engage:  { ...engageRows[0],                     tiers:   tierRows    },
      updated_at: new Date().toISOString(),
    };
    setCache('race', data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── RFM ───────────────────────────────────────────────────────────────────────
app.get('/api/rfm', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const cacheKey = `rfm${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[segs], [recDist], [freqDist]] = await Promise.all([

      pool.execute(`
        SELECT
          SUM(CASE WHEN r>=4 AND f>=4 THEN 1 ELSE 0 END)                            AS champions,
          SUM(CASE WHEN r>=3 AND f>=4 AND NOT(r>=4 AND f>=4) THEN 1 ELSE 0 END)     AS loyal,
          SUM(CASE WHEN r>=4 AND f BETWEEN 2 AND 3 THEN 1 ELSE 0 END)               AS potential,
          SUM(CASE WHEN r>=4 AND f=1 THEN 1 ELSE 0 END)                              AS new_members,
          SUM(CASE WHEN r=3 AND f BETWEEN 2 AND 3 THEN 1 ELSE 0 END)                AS needs_attention,
          SUM(CASE WHEN r<=2 AND f>=3 THEN 1 ELSE 0 END)                             AS at_risk,
          SUM(CASE WHEN r=1 AND f>=4 THEN 1 ELSE 0 END)                              AS cant_lose,
          SUM(CASE WHEN r<=2 AND f<=2 THEN 1 ELSE 0 END)                             AS hibernating,
          COUNT(*)                                                                    AS total,
          ROUND(AVG(recency_days),0)                                                  AS avg_recency_days,
          ROUND(AVG(freq),2)                                                          AS avg_frequency
        FROM (
          SELECT
            DATEDIFF(CURDATE(), member_lastlogin) AS recency_days,
            COALESCE(member_report_use_topupmoney_count, 0) AS freq,
            CASE WHEN DATEDIFF(CURDATE(),member_lastlogin)<=30  THEN 5
                 WHEN DATEDIFF(CURDATE(),member_lastlogin)<=90  THEN 4
                 WHEN DATEDIFF(CURDATE(),member_lastlogin)<=180 THEN 3
                 WHEN DATEDIFF(CURDATE(),member_lastlogin)<=365 THEN 2
                 ELSE 1 END AS r,
            CASE WHEN COALESCE(member_report_use_topupmoney_count,0)>=5 THEN 5
                 WHEN COALESCE(member_report_use_topupmoney_count,0)>=3 THEN 4
                 WHEN COALESCE(member_report_use_topupmoney_count,0)>=2 THEN 3
                 WHEN COALESCE(member_report_use_topupmoney_count,0)>=1 THEN 2
                 ELSE 1 END AS f
          FROM member WHERE member_lastlogin IS NOT NULL ${af}
        ) t
      `),

      pool.execute(`
        SELECT
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin)<=7             THEN 1 ELSE 0 END) AS d7,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) BETWEEN 8  AND 30  THEN 1 ELSE 0 END) AS d30,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) BETWEEN 31 AND 90  THEN 1 ELSE 0 END) AS d90,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) BETWEEN 91 AND 180 THEN 1 ELSE 0 END) AS d180,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) BETWEEN 181 AND 365 THEN 1 ELSE 0 END) AS d365,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) > 365               THEN 1 ELSE 0 END) AS d365plus
        FROM member WHERE member_lastlogin IS NOT NULL ${af}
      `),

      pool.execute(`
        SELECT
          SUM(CASE WHEN COALESCE(member_report_use_topupmoney_count,0)=0           THEN 1 ELSE 0 END) AS f0,
          SUM(CASE WHEN member_report_use_topupmoney_count=1                         THEN 1 ELSE 0 END) AS f1,
          SUM(CASE WHEN member_report_use_topupmoney_count=2                         THEN 1 ELSE 0 END) AS f2,
          SUM(CASE WHEN member_report_use_topupmoney_count BETWEEN 3 AND 5           THEN 1 ELSE 0 END) AS f3_5,
          SUM(CASE WHEN member_report_use_topupmoney_count > 5                       THEN 1 ELSE 0 END) AS f5plus
        FROM member WHERE member_lastlogin IS NOT NULL ${af}
      `),
    ]);

    const data = { segments: segs[0], recency_dist: recDist[0], freq_dist: freqDist[0], updated_at: new Date().toISOString() };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── COHORT ────────────────────────────────────────────────────────────────────
app.get('/api/cohort', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const cacheKey = `cohort${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[yearlyRows], [monthlyRows]] = await Promise.all([

      pool.execute(`
        SELECT
          YEAR(member_dateregister)                                                                   AS cohort_year,
          COUNT(*)                                                                                     AS cohort_size,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 30  DAY) THEN 1 ELSE 0 END) AS active_30d,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90  DAY) THEN 1 ELSE 0 END) AS active_90d,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 180 DAY) THEN 1 ELSE 0 END) AS active_180d,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 365 DAY) THEN 1 ELSE 0 END) AS active_365d
        FROM member
        WHERE member_dateregister IS NOT NULL AND YEAR(member_dateregister) BETWEEN 2019 AND 2026 ${af}
        GROUP BY cohort_year ORDER BY cohort_year
      `),

      pool.execute(`
        SELECT
          DATE_FORMAT(member_dateregister,'%Y-%m')                                                     AS cohort_month,
          COUNT(*)                                                                                       AS cohort_size,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90  DAY) THEN 1 ELSE 0 END) AS active_90d,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 365 DAY) THEN 1 ELSE 0 END) AS active_365d
        FROM member
        WHERE member_dateregister >= '2023-01-01' ${af}
        GROUP BY cohort_month ORDER BY cohort_month
      `),
    ]);

    const data = { yearly: yearlyRows, monthly: monthlyRows, updated_at: new Date().toISOString() };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── BCG ───────────────────────────────────────────────────────────────────────
app.get('/api/bcg', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const afm      = agentFilter(agent, 'm');
    const cacheKey = `bcg${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[shopRows]] = await Promise.all([
      pool.execute(`
        SELECT
          s.shop_id,
          COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', s.shop_id)) AS shop_name,
          COUNT(m.member_id)                                                    AS total_members,
          SUM(CASE WHEN m.member_dateregister >= '2025-04-01' THEN 1 ELSE 0 END)                                                        AS new_12m,
          SUM(CASE WHEN m.member_dateregister >= '2024-04-01' AND m.member_dateregister < '2025-04-01' THEN 1 ELSE 0 END)               AS prev_12m
        FROM shop s
        INNER JOIN member m ON s.shop_id = m.shop_id
        WHERE (s.shop_disable IS NULL OR s.shop_disable != 'Y') ${afm}
        GROUP BY s.shop_id, s.shop_name
        HAVING total_members >= 20
        ORDER BY total_members DESC
        LIMIT 120
      `),
    ]);

    const total = shopRows.reduce((s, r) => s + Number(r.total_members), 0);
    const avg   = total / shopRows.length;

    const shops = shopRows.map(r => {
      const newN  = Number(r.new_12m);
      const prevN = Number(r.prev_12m);
      const growthRate = prevN > 0
        ? Math.round((newN - prevN) / prevN * 1000) / 10
        : (newN > 0 ? 100 : 0);
      const relShare  = Math.round(Number(r.total_members) / avg * 100) / 100;
      const quadrant  = relShare >= 1
        ? (growthRate >= 0 ? 'star'     : 'cash_cow')
        : (growthRate >= 0 ? 'question' : 'dog');
      return {
        shop_id:       Number(r.shop_id),
        shop_name:     r.shop_name,
        total_members: Number(r.total_members),
        new_12m:       newN,
        prev_12m:      prevN,
        growth_rate:   growthRate,
        rel_share:     relShare,
        quadrant,
      };
    });

    const qc = shops.reduce((a, s) => { a[s.quadrant] = (a[s.quadrant]||0)+1; return a; }, {});
    const data = { shops, quadrant_counts: qc, avg_members: Math.round(avg), updated_at: new Date().toISOString() };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── STP ───────────────────────────────────────────────────────────────────────
app.get('/api/stp', async (req, res) => {
  try {
    const fresh = req.query.refresh === '1';
    const hit   = getCache('stp');
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[tierRows], [actRows], [chanRows], [genderRows], [yearRows]] = await Promise.all([

      pool.execute(`
        SELECT g.membergroup_name AS name, COUNT(*) AS count,
          ROUND(AVG(m.member_point),0) AS avg_points
        FROM memberingroup mi
        JOIN membergroup g  ON mi.membergroup_id = g.membergroup_id
        JOIN member m       ON mi.member_id = m.member_id
        GROUP BY g.membergroup_name ORDER BY count DESC LIMIT 8
      `),

      pool.execute(`
        SELECT
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin)<=30                                 THEN 1 ELSE 0 END) AS active_30d,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) BETWEEN 31 AND 90                   THEN 1 ELSE 0 END) AS active_31_90d,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) BETWEEN 91 AND 365                  THEN 1 ELSE 0 END) AS active_91_365d,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin) > 365 OR member_lastlogin IS NULL   THEN 1 ELSE 0 END) AS dormant
        FROM member
      `),

      pool.execute(`
        SELECT
          SUM(CASE WHEN member_linetoken    IS NOT NULL THEN 1 ELSE 0 END)                          AS via_line,
          SUM(CASE WHEN member_facebook_id  IS NOT NULL THEN 1 ELSE 0 END)                          AS via_facebook,
          COUNT(*) - SUM(CASE WHEN member_linetoken IS NOT NULL THEN 1 ELSE 0 END)
                   - SUM(CASE WHEN member_facebook_id IS NOT NULL THEN 1 ELSE 0 END)                AS via_other
        FROM member
      `),

      pool.execute(`
        SELECT
          SUM(CASE WHEN member_sex IN ('1','ชาย')   THEN 1 ELSE 0 END) AS male,
          SUM(CASE WHEN member_sex IN ('2','หญิง')  THEN 1 ELSE 0 END) AS female,
          SUM(CASE WHEN member_sex IN ('3','อื่นๆ') THEN 1 ELSE 0 END) AS other,
          SUM(CASE WHEN member_sex IS NULL OR member_sex NOT IN ('1','2','3','ชาย','หญิง','อื่นๆ') THEN 1 ELSE 0 END) AS unknown
        FROM member
      `),

      pool.execute(`
        SELECT YEAR(member_dateregister) AS year, COUNT(*) AS count
        FROM member
        WHERE member_dateregister IS NOT NULL AND YEAR(member_dateregister) BETWEEN 2019 AND 2026
        GROUP BY year ORDER BY year
      `),
    ]);

    const data = {
      tiers:                tierRows,
      activity:             actRows[0],
      channels:             chanRows[0],
      gender:               genderRows[0],
      registration_by_year: yearRows,
      updated_at:           new Date().toISOString(),
    };
    setCache('stp', data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── BSC ───────────────────────────────────────────────────────────────────────
app.get('/api/bsc', async (req, res) => {
  try {
    const fresh = req.query.refresh === '1';
    const hit   = getCache('bsc');
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[finRows], [custRows], [procRows], [growRows]] = await Promise.all([

      pool.execute(`
        SELECT
          COUNT(DISTINCT member_id)                                                                    AS paid_members,
          COUNT(*)                                                                                      AS total_transactions,
          ROUND(AVG(topupmoney_amount),0)                                                              AS avg_transaction,
          (SELECT COUNT(*) FROM topupmoney WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) AND YEAR(topupmoney_datetime)=2025) AS tx_2025,
          (SELECT COUNT(*) FROM topupmoney WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) AND YEAR(topupmoney_datetime)=2024) AS tx_2024
        FROM topupmoney
        WHERE topupmoney_notcancel != 'Y' OR topupmoney_notcancel IS NULL
      `),

      pool.execute(`
        SELECT
          COUNT(*)                                                                                           AS total_members,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin)<=90  THEN 1 ELSE 0 END)                    AS active_90d,
          SUM(CASE WHEN DATEDIFF(CURDATE(),member_lastlogin)<=365 THEN 1 ELSE 0 END)                    AS active_365d,
          SUM(CASE WHEN YEAR(member_dateregister)=2025 THEN 1 ELSE 0 END)                                  AS new_2025,
          SUM(CASE WHEN YEAR(member_dateregister)=2024 THEN 1 ELSE 0 END)                                  AS new_2024,
          SUM(CASE WHEN YEAR(member_dateregister)=2023 THEN 1 ELSE 0 END)                                  AS new_2023
        FROM member
      `),

      pool.execute(`
        SELECT
          (SELECT COUNT(DISTINCT member_id) FROM pointhistory WHERE pointhistory_type IN ('add','New member'))  AS activated,
          (SELECT COUNT(*) FROM member)                                                                          AS total_members,
          (SELECT COUNT(*) FROM promotionrecieve)                                                                AS promo_uses,
          (SELECT COUNT(*) FROM couponrecieve)                                                                   AS coupon_uses,
          (SELECT COUNT(DISTINCT shop_id) FROM member WHERE member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) AS active_shops,
          (SELECT COUNT(*) FROM shop WHERE shop_disable IS NULL OR shop_disable != 'Y')                         AS total_shops
        FROM dual
      `),

      pool.execute(`
        SELECT
          (SELECT SUM(CASE WHEN member_linetoken IS NOT NULL THEN 1 ELSE 0 END) FROM member) AS line_members,
          (SELECT COUNT(*) FROM member)                                                        AS total_members,
          (SELECT COUNT(*) FROM shop WHERE shop_datestart >= '2025-01-01')                    AS new_shops_2025,
          (SELECT COUNT(*) FROM shop WHERE shop_datestart >= '2024-01-01' AND shop_datestart < '2025-01-01') AS new_shops_2024,
          (SELECT COUNT(DISTINCT membergroup_id) FROM memberingroup)                          AS active_tiers
        FROM dual
      `),
    ]);

    const f = finRows[0],  c = custRows[0],  p = procRows[0],  g = growRows[0];

    const data = {
      financial: {
        paid_members:       Number(f.paid_members),
        total_transactions: Number(f.total_transactions),
        avg_transaction:    Number(f.avg_transaction),
        revenue_growth_pct: f.tx_2024 > 0 ? Math.round((f.tx_2025 - f.tx_2024) / f.tx_2024 * 100) : 0,
        tx_2025:            Number(f.tx_2025),
        tx_2024:            Number(f.tx_2024),
      },
      customer: {
        total_members:      Number(c.total_members),
        active_90d:         Number(c.active_90d),
        active_365d:        Number(c.active_365d),
        retention_90d_pct:  Math.round(Number(c.active_90d)  / Number(c.total_members) * 1000) / 10,
        retention_365d_pct: Math.round(Number(c.active_365d) / Number(c.total_members) * 1000) / 10,
        new_2025:           Number(c.new_2025),
        new_2024:           Number(c.new_2024),
        new_2023:           Number(c.new_2023),
        growth_yoy_pct:     c.new_2024 > 0 ? Math.round((c.new_2025 - c.new_2024) / c.new_2024 * 100) : 0,
      },
      process: {
        activated:          Number(p.activated),
        total_members:      Number(p.total_members),
        activation_pct:     Math.round(Number(p.activated) / Number(p.total_members) * 1000) / 10,
        promo_uses:         Number(p.promo_uses),
        coupon_uses:        Number(p.coupon_uses),
        active_shops:       Number(p.active_shops),
        total_shops:        Number(p.total_shops),
        shop_active_pct:    Math.round(Number(p.active_shops) / Number(p.total_shops) * 1000) / 10,
      },
      growth: {
        line_members:       Number(g.line_members),
        total_members:      Number(g.total_members),
        line_pct:           Math.round(Number(g.line_members) / Number(g.total_members) * 1000) / 10,
        new_shops_2025:     Number(g.new_shops_2025),
        new_shops_2024:     Number(g.new_shops_2024),
        new_shops_growth_pct: g.new_shops_2024 > 0 ? Math.round((g.new_shops_2025 - g.new_shops_2024) / g.new_shops_2024 * 100) : 0,
        active_tiers:       Number(g.active_tiers),
      },
      updated_at: new Date().toISOString(),
    };

    setCache('bsc', data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── CHURN RISK ────────────────────────────────────────────────────────────────
app.get('/api/churn', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const afm      = agentFilter(agent, 'm');
    const cacheKey = `churn${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[summaryRows], [byMonthRows], [topRiskRows], [byShopRows]] = await Promise.all([

      pool.execute(`
        SELECT
          SUM(CASE WHEN member_lastlogin BETWEEN DATE_SUB(CURDATE(), INTERVAL 180 DAY) AND DATE_SUB(CURDATE(), INTERVAL 90 DAY)  THEN 1 ELSE 0 END) AS risk_90_180,
          SUM(CASE WHEN member_lastlogin BETWEEN DATE_SUB(CURDATE(), INTERVAL 365 DAY) AND DATE_SUB(CURDATE(), INTERVAL 181 DAY) THEN 1 ELSE 0 END) AS risk_180_365,
          SUM(CASE WHEN member_lastlogin < DATE_SUB(CURDATE(), INTERVAL 365 DAY)                                                 THEN 1 ELSE 0 END) AS lost_365plus,
          SUM(CASE WHEN member_lastlogin BETWEEN DATE_SUB(CURDATE(), INTERVAL 365 DAY) AND DATE_SUB(CURDATE(), INTERVAL 90 DAY)
            AND COALESCE(member_report_use_topupmoney_count,0) >= 2                                                               THEN 1 ELSE 0 END) AS high_value_at_risk,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)                                                 THEN 1 ELSE 0 END) AS active,
          COUNT(*) AS total
        FROM member WHERE member_lastlogin IS NOT NULL ${af}
      `),

      pool.execute(`
        SELECT DATE_FORMAT(member_lastlogin,'%Y-%m') AS month, COUNT(*) AS count
        FROM member
        WHERE member_lastlogin BETWEEN '2022-01-01' AND '2025-10-01' ${af}
        GROUP BY month ORDER BY month
      `),

      pool.execute(`
        SELECT
          m.member_id,
          DATEDIFF(CURDATE(), m.member_lastlogin)                                        AS days_silent,
          COALESCE(m.member_report_use_topupmoney_count,0)                               AS tx_count,
          COALESCE(m.member_point,0)                                                     AS points,
          COALESCE(NULLIF(TRIM(s.shop_name),''),CONCAT('Shop #',m.shop_id))              AS shop_name,
          CASE
            WHEN m.member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 180 DAY) THEN 'warning'
            WHEN m.member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 365 DAY) THEN 'danger'
            ELSE 'lost'
          END AS risk_level
        FROM member m
        LEFT JOIN shop s ON m.shop_id = s.shop_id
        WHERE m.member_lastlogin IS NOT NULL
          AND m.member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 365 DAY)
          AND m.member_lastlogin <= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
          AND COALESCE(m.member_report_use_topupmoney_count,0) >= 2 ${afm}
        ORDER BY tx_count DESC, days_silent ASC
        LIMIT 100
      `),

      pool.execute(`
        SELECT
          COALESCE(NULLIF(TRIM(s.shop_name),''),CONCAT('Shop #',m.shop_id)) AS shop_name,
          COUNT(*) AS at_risk_count
        FROM member m
        LEFT JOIN shop s ON m.shop_id = s.shop_id
        WHERE m.member_lastlogin IS NOT NULL
          AND m.member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 365 DAY)
          AND m.member_lastlogin <= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
          AND COALESCE(m.member_report_use_topupmoney_count,0) >= 2 ${afm}
        GROUP BY m.shop_id, s.shop_name
        ORDER BY at_risk_count DESC
        LIMIT 10
      `),
    ]);

    const data = {
      summary:    summaryRows[0],
      by_month:   byMonthRows,
      top_risk:   topRiskRows,
      by_shop:    byShopRows,
      updated_at: new Date().toISOString(),
    };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── TIME PATTERNS ─────────────────────────────────────────────────────────────
app.get('/api/timepatterns', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const cacheKey = `timepatterns${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[heatmapRows], [byHourRows], [byDowRows], [monthlyRows]] = await Promise.all([

      pool.execute(`
        SELECT
          DAYOFWEEK(pointhistory_datetime) AS dow,
          HOUR(pointhistory_datetime)      AS hour,
          COUNT(*)                         AS events
        FROM pointhistory
        WHERE pointhistory_datetime IS NOT NULL
          AND pointhistory_type = 'add'
          AND pointhistory_datetime >= '2023-01-01' ${af}
        GROUP BY dow, hour ORDER BY dow, hour
      `),

      pool.execute(`
        SELECT HOUR(pointhistory_datetime) AS hour, COUNT(*) AS events
        FROM pointhistory
        WHERE pointhistory_type = 'add'
          AND pointhistory_datetime IS NOT NULL
          AND pointhistory_datetime >= '2023-01-01' ${af}
        GROUP BY hour ORDER BY hour
      `),

      pool.execute(`
        SELECT DAYOFWEEK(pointhistory_datetime) AS dow, COUNT(*) AS events
        FROM pointhistory
        WHERE pointhistory_type = 'add'
          AND pointhistory_datetime IS NOT NULL
          AND pointhistory_datetime >= '2023-01-01' ${af}
        GROUP BY dow ORDER BY dow
      `),

      pool.execute(`
        SELECT DATE_FORMAT(pointhistory_datetime,'%Y-%m') AS month, COUNT(*) AS events
        FROM pointhistory
        WHERE pointhistory_type = 'add'
          AND pointhistory_datetime >= '2023-01-01' ${af}
        GROUP BY month ORDER BY month
      `),
    ]);

    const data = {
      heatmap:    heatmapRows,
      by_hour:    byHourRows,
      by_dow:     byDowRows,
      monthly:    monthlyRows,
      updated_at: new Date().toISOString(),
    };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── CLV (Customer Lifetime Value) ─────────────────────────────────────────────
app.get('/api/clv', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const afm      = agentFilter(agent, 'm');
    const cacheKey = `clv${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[summaryRows], [memberSpendRows], [monthlyRows], [shopRows]] = await Promise.all([
      pool.execute(`SELECT COUNT(*) AS total_members FROM member WHERE 1=1 ${af}`),
      pool.execute(`
        SELECT member_id, SUM(topupmoney_amount) AS total_spend, COUNT(*) AS tx_count
        FROM topupmoney WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) ${af}
        GROUP BY member_id
      `),
      pool.execute(`
        SELECT DATE_FORMAT(topupmoney_datetime,'%Y-%m') AS month,
               COUNT(*) AS transactions, ROUND(SUM(topupmoney_amount),0) AS revenue
        FROM topupmoney
        WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) AND topupmoney_datetime >= '2023-01-01' ${af}
        GROUP BY month ORDER BY month
      `),
      pool.execute(`
        SELECT m.shop_id, COUNT(DISTINCT m.member_id) AS members,
               ROUND(SUM(t.topupmoney_amount),0) AS total_revenue,
               ROUND(AVG(t.topupmoney_amount),0) AS avg_topup
        FROM member m
        JOIN topupmoney t ON m.member_id=t.member_id AND (t.topupmoney_notcancel!='Y' OR t.topupmoney_notcancel IS NULL)
        WHERE 1=1 ${afm}
        GROUP BY m.shop_id ORDER BY total_revenue DESC LIMIT 10
      `),
    ]);

    const sorted = [...memberSpendRows].sort((a, b) => Number(b.total_spend) - Number(a.total_spend));
    const n = sorted.length;
    const p80 = Number(sorted[Math.floor(n * 0.20)]?.total_spend || 0);
    const p50 = Number(sorted[Math.floor(n * 0.50)]?.total_spend || 0);
    const p20 = Number(sorted[Math.floor(n * 0.80)]?.total_spend || 0);
    let totalRev = 0, segs = { Champions:[0,0], Loyal:[0,0], Potential:[0,0], AtRisk:[0,0] };
    for (const r of sorted) {
      const s = Number(r.total_spend);
      totalRev += s;
      const k = s >= p80 ? 'Champions' : s >= p50 ? 'Loyal' : s >= p20 ? 'Potential' : 'AtRisk';
      segs[k][0]++; segs[k][1] += s;
    }
    const totalTx = memberSpendRows.reduce((acc, r) => acc + Number(r.tx_count), 0);
    const avgTx = n > 0 ? totalTx / n : 0;
    const avg_topup = totalTx > 0 ? Math.round(totalRev / totalTx) : 0;
    const data = {
      summary: { ...summaryRows[0], paying_members: n, avg_topup,
        avg_clv: n > 0 ? Math.round(totalRev / n) : 0,
        avg_transactions: Math.round(avgTx * 100) / 100, total_revenue: totalRev },
      segments: [
        { name:'Champions', count:segs.Champions[0], avg_spend:segs.Champions[0]>0?Math.round(segs.Champions[1]/segs.Champions[0]):0, pct_revenue:totalRev>0?Math.round(segs.Champions[1]/totalRev*100):0 },
        { name:'Loyal',     count:segs.Loyal[0],     avg_spend:segs.Loyal[0]>0?Math.round(segs.Loyal[1]/segs.Loyal[0]):0,         pct_revenue:totalRev>0?Math.round(segs.Loyal[1]/totalRev*100):0 },
        { name:'Potential', count:segs.Potential[0], avg_spend:segs.Potential[0]>0?Math.round(segs.Potential[1]/segs.Potential[0]):0, pct_revenue:totalRev>0?Math.round(segs.Potential[1]/totalRev*100):0 },
        { name:'At Risk',   count:segs.AtRisk[0],   avg_spend:segs.AtRisk[0]>0?Math.round(segs.AtRisk[1]/segs.AtRisk[0]):0,       pct_revenue:totalRev>0?Math.round(segs.AtRisk[1]/totalRev*100):0 },
      ],
      monthly: monthlyRows, top_shops: shopRows, updated_at: new Date().toISOString(),
    };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── FUNNEL ────────────────────────────────────────────────────────────────────
app.get('/api/funnel', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const cacheKey = `funnel${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[stageRows], [regMonthlyRows], [convMonthlyRows]] = await Promise.all([
      pool.execute(`
        SELECT
          (SELECT COUNT(*) FROM member WHERE 1=1 ${af}) AS registered,
          (SELECT COUNT(DISTINCT member_id) FROM pointhistory WHERE pointhistory_type IN ('add','New member') ${af}) AS activated,
          (SELECT COUNT(DISTINCT member_id) FROM promotionrecieve WHERE 1=1 ${af}) AS promo_engaged,
          (SELECT COUNT(DISTINCT member_id) FROM topupmoney WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) ${af}) AS converted,
          (SELECT COUNT(DISTINCT member_id) FROM member WHERE member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY) ${af}) AS retained
      `),
      pool.execute(`
        SELECT DATE_FORMAT(member_dateregister,'%Y-%m') AS month, COUNT(*) AS registered
        FROM member WHERE member_dateregister >= '2022-01-01' ${af} GROUP BY month ORDER BY month
      `),
      pool.execute(`
        SELECT DATE_FORMAT(topupmoney_datetime,'%Y-%m') AS month, COUNT(DISTINCT member_id) AS new_payers
        FROM topupmoney WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) AND topupmoney_datetime >= '2022-01-01' ${af}
        GROUP BY month ORDER BY month
      `),
    ]);

    const s = stageRows[0];
    const reg=Number(s.registered), act=Number(s.activated), promo=Number(s.promo_engaged), conv=Number(s.converted), ret=Number(s.retained);
    const data = {
      stages: [
        { stage:'Registered', label_th:'สมัครสมาชิก', count:reg, rate:100 },
        { stage:'Activated',  label_th:'เริ่มใช้งาน',  count:act, rate:reg>0?+(act/reg*100).toFixed(1):0 },
        { stage:'Promo Engaged', label_th:'รับโปรโมชั่น', count:promo, rate:reg>0?+(promo/reg*100).toFixed(1):0 },
        { stage:'Converted',  label_th:'ชำระเงิน',     count:conv, rate:reg>0?+(conv/reg*100).toFixed(1):0 },
        { stage:'Retained',   label_th:'ยังใช้งานอยู่',  count:ret, rate:reg>0?+(ret/reg*100).toFixed(1):0 },
      ],
      dropoff: [
        { from:'Registered→Activated', lost:reg-act, drop_rate:reg>0?+((reg-act)/reg*100).toFixed(1):0 },
        { from:'Activated→Promo',      lost:act-promo, drop_rate:act>0?+((act-promo)/act*100).toFixed(1):0 },
        { from:'Promo→Converted',      lost:promo-conv, drop_rate:promo>0?+((promo-conv)/promo*100).toFixed(1):0 },
        { from:'Converted→Retained',   lost:conv-ret, drop_rate:conv>0?+((conv-ret)/conv*100).toFixed(1):0 },
      ],
      monthly_registrations: regMonthlyRows,
      monthly_conversions: convMonthlyRows,
      updated_at: new Date().toISOString(),
    };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── PARETO ────────────────────────────────────────────────────────────────────
app.get('/api/pareto', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const cacheKey = `pareto${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[memberSpendRows], [shopMemberRows], [groupRows]] = await Promise.all([
      pool.execute(`
        SELECT member_id, SUM(topupmoney_amount) AS total_spend
        FROM topupmoney WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) ${af}
        GROUP BY member_id ORDER BY total_spend DESC
      `),
      pool.execute(`
        SELECT shop_id, COUNT(member_id) AS member_count FROM member WHERE 1=1 ${af} GROUP BY shop_id ORDER BY member_count DESC
      `),
      pool.execute(`
        SELECT g.membergroup_name AS name, COUNT(mi.member_id) AS count
        FROM membergroup g JOIN memberingroup mi ON g.membergroup_id=mi.membergroup_id
        GROUP BY g.membergroup_name ORDER BY count DESC LIMIT 8
      `),
    ]);

    const spends = memberSpendRows.map(r => Number(r.total_spend));
    const totalRev = spends.reduce((s, v) => s + v, 0);
    let cumRev = 0, membersFor80 = 0;
    for (const v of spends) { cumRev += v; membersFor80++; if (cumRev >= totalRev * 0.8) break; }

    const shopCounts = shopMemberRows.map(r => Number(r.member_count));
    const totalMem = shopCounts.reduce((s, v) => s + v, 0);
    let cumMem = 0, shopsFor80 = 0;
    for (const v of shopCounts) { cumMem += v; shopsFor80++; if (cumMem >= totalMem * 0.8) break; }

    const top10Rev = spends.slice(0, Math.max(1, Math.floor(spends.length * 0.1))).reduce((s, v) => s + v, 0);
    const memberCurve = [10,20,30,40,50,60,70,80,90,100].map(p => {
      const n = Math.floor(spends.length * p / 100);
      const r = spends.slice(0, n).reduce((s, v) => s + v, 0);
      return { pct_members: p, pct_revenue: totalRev > 0 ? Math.round(r / totalRev * 100) : 0 };
    });

    const data = {
      summary: {
        total_paying_members: spends.length,
        total_revenue: totalRev,
        total_shops: shopMemberRows.length,
        total_members: totalMem,
        members_for_80pct: membersFor80,
        member_pareto_pct: spends.length > 0 ? Math.round(membersFor80 / spends.length * 100) : 0,
        shops_for_80pct: shopsFor80,
        shop_pareto_pct: shopMemberRows.length > 0 ? Math.round(shopsFor80 / shopMemberRows.length * 100) : 0,
        top10_revenue_pct: totalRev > 0 ? Math.round(top10Rev / totalRev * 100) : 0,
      },
      member_curve: memberCurve,
      top_groups: groupRows,
      updated_at: new Date().toISOString(),
    };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── NPS PROXY ────────────────────────────────────────────────────────────────
app.get('/api/nps', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const cacheKey = `nps${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[summaryRows], [trendRows], [groupRows]] = await Promise.all([
      pool.execute(`
        SELECT
          COUNT(*) AS total_members,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
                   AND COALESCE(member_report_use_topupmoney_count,0) >= 3 THEN 1 ELSE 0 END) AS promoters,
          SUM(CASE WHEN member_lastlogin IS NULL
                    OR member_lastlogin < DATE_SUB(CURDATE(), INTERVAL 365 DAY) THEN 1 ELSE 0 END) AS detractors
        FROM member WHERE 1=1 ${af}
      `),
      pool.execute(`
        SELECT DATE_FORMAT(member_dateregister,'%Y-%m') AS month, COUNT(*) AS new_members
        FROM member WHERE member_dateregister >= '2022-01-01' ${af} GROUP BY month ORDER BY month
      `),
      pool.execute(`
        SELECT g.membergroup_name AS name, COUNT(mi.member_id) AS count
        FROM membergroup g JOIN memberingroup mi ON g.membergroup_id=mi.membergroup_id
        GROUP BY g.membergroup_name ORDER BY count DESC LIMIT 8
      `),
    ]);

    const s = summaryRows[0];
    const total = Number(s.total_members);
    const promoters = Number(s.promoters);
    const detractors = Number(s.detractors);
    const passives = total - promoters - detractors;
    const data = {
      summary: { total_members:total, promoters, passives, detractors,
        promoter_pct:total>0?Math.round(promoters/total*100):0,
        passive_pct:total>0?Math.round(passives/total*100):0,
        detractor_pct:total>0?Math.round(detractors/total*100):0,
        proxy_nps:total>0?Math.round((promoters-detractors)/total*100):0,
      },
      monthly_new: trendRows, groups: groupRows, updated_at: new Date().toISOString(),
    };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── ANSOFF MATRIX ─────────────────────────────────────────────────────────────
app.get('/api/ansoff', async (req, res) => {
  try {
    const fresh = req.query.refresh === '1';
    const hit   = getCache('ansoff');
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[penetRows], [devRows], [productRows], [diversRows], [trendRows]] = await Promise.all([
      pool.execute(`
        SELECT COUNT(*) AS total_members,
          (SELECT COUNT(DISTINCT member_id) FROM topupmoney WHERE topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) AS paying_members,
          (SELECT COUNT(*) FROM member WHERE member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) AS active_90d,
          (SELECT ROUND(AVG(topupmoney_amount),0) FROM topupmoney WHERE topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) AS avg_spend
        FROM member
      `),
      pool.execute(`
        SELECT COUNT(*) AS total_shops,
          SUM(CASE WHEN shop_datestart >= '2025-01-01' THEN 1 ELSE 0 END) AS new_2025,
          SUM(CASE WHEN shop_datestart >= '2024-01-01' AND shop_datestart < '2025-01-01' THEN 1 ELSE 0 END) AS new_2024,
          SUM(CASE WHEN shop_datestart >= '2023-01-01' AND shop_datestart < '2024-01-01' THEN 1 ELSE 0 END) AS new_2023
        FROM shop WHERE shop_disable IS NULL OR shop_disable != 'Y'
      `),
      pool.execute(`
        SELECT COUNT(DISTINCT membergroup_id) AS tier_count,
          (SELECT COUNT(*) FROM promotionrecieve) AS promo_uses,
          (SELECT COUNT(*) FROM couponrecieve) AS coupon_uses
        FROM memberingroup
      `),
      pool.execute(`
        SELECT SUM(CASE WHEN member_linetoken IS NOT NULL THEN 1 ELSE 0 END) AS line_members,
               SUM(CASE WHEN member_facebook_id IS NOT NULL THEN 1 ELSE 0 END) AS fb_members,
               COUNT(*) AS total
        FROM member
      `),
      pool.execute(`
        SELECT YEAR(member_dateregister) AS year, COUNT(*) AS members
        FROM member WHERE member_dateregister IS NOT NULL GROUP BY year ORDER BY year
      `),
    ]);

    const data = {
      penetration: penetRows[0],
      market_dev:  devRows[0],
      product_dev: productRows[0],
      diversification: diversRows[0],
      trend: trendRows,
      updated_at: new Date().toISOString(),
    };
    setCache('ansoff', data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── 7P MARKETING MIX ─────────────────────────────────────────────────────────
app.get('/api/sevenpee', async (req, res) => {
  try {
    const fresh = req.query.refresh === '1';
    const hit   = getCache('sevenpee');
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    const [[productRows], [priceRows], [placeRows], [promotionRows], [peopleRows], [processRows], [physicalRows]] = await Promise.all([
      pool.execute(`SELECT COUNT(DISTINCT membergroup_id) AS tier_count, (SELECT COUNT(*) FROM memberingroup) AS tier_members FROM membergroup`),
      pool.execute(`SELECT ROUND(AVG(topupmoney_amount),0) AS avg_price, ROUND(MIN(topupmoney_amount),0) AS min_price, ROUND(MAX(topupmoney_amount),0) AS max_price, COUNT(*) AS transactions FROM topupmoney WHERE topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL`),
      pool.execute(`SELECT COUNT(*) AS total_shops, SUM(CASE WHEN shop_datestart>='2025-01-01' THEN 1 ELSE 0 END) AS new_2025, (SELECT COUNT(DISTINCT shop_id) FROM member) AS shops_with_members FROM shop WHERE shop_disable IS NULL OR shop_disable!='Y'`),
      pool.execute(`SELECT COUNT(*) AS promo_uses, COUNT(DISTINCT member_id) AS promo_users, (SELECT COUNT(*) FROM couponrecieve) AS coupon_uses, (SELECT COUNT(DISTINCT member_id) FROM couponrecieve) AS coupon_users FROM promotionrecieve`),
      pool.execute(`SELECT COUNT(*) AS total_members, SUM(CASE WHEN member_lastlogin>=DATE_SUB(CURDATE(),INTERVAL 90 DAY) THEN 1 ELSE 0 END) AS active_90d FROM member`),
      pool.execute(`SELECT (SELECT COUNT(*) FROM member) AS total, (SELECT COUNT(DISTINCT member_id) FROM pointhistory WHERE pointhistory_type IN ('add','New member')) AS activated, (SELECT COUNT(DISTINCT member_id) FROM topupmoney WHERE topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) AS paid`),
      pool.execute(`SELECT SUM(CASE WHEN member_linetoken IS NOT NULL THEN 1 ELSE 0 END) AS line_connected, SUM(CASE WHEN member_facebook_id IS NOT NULL THEN 1 ELSE 0 END) AS fb_connected, COUNT(*) AS total FROM member`),
    ]);

    const data = {
      product: productRows[0], price: priceRows[0], place: placeRows[0],
      promotion: promotionRows[0], people: peopleRows[0], process: processRows[0], physical: physicalRows[0],
      updated_at: new Date().toISOString(),
    };
    setCache('sevenpee', data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── OKR DASHBOARD ────────────────────────────────────────────────────────────
app.get('/api/okr', async (req, res) => {
  try {
    const fresh    = req.query.refresh === '1';
    const agent    = req.query.agent;
    const af       = agentFilter(agent);
    const cacheKey = `okr${agentSuffix(agent)}`;
    const hit      = getCache(cacheKey);
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    // member scan covers all metrics — paying_members/repeat_buyers from pre-computed column
    const [[memberRows], [avgTopupRows], [promoRows], [trendRows]] = await Promise.all([
      pool.execute(`
        SELECT
          COUNT(*) AS total_members,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY) THEN 1 ELSE 0 END) AS active_90d,
          SUM(CASE WHEN member_dateregister >= '2026-01-01' THEN 1 ELSE 0 END) AS new_2026,
          SUM(CASE WHEN member_dateregister >= '2025-01-01' AND member_dateregister < '2026-01-01' THEN 1 ELSE 0 END) AS new_2025,
          SUM(CASE WHEN member_linetoken IS NOT NULL THEN 1 ELSE 0 END) AS line_connected,
          SUM(CASE WHEN COALESCE(member_report_use_topupmoney_count,0) > 0 THEN 1 ELSE 0 END) AS paying_members,
          SUM(CASE WHEN COALESCE(member_report_use_topupmoney_count,0) >= 2 THEN 1 ELSE 0 END) AS repeat_buyers
        FROM member WHERE 1=1 ${af}
      `),
      pool.execute(`
        SELECT ROUND(AVG(topupmoney_amount),0) AS avg_topup
        FROM topupmoney WHERE (topupmoney_notcancel != 'Y' OR topupmoney_notcancel IS NULL) ${af}
      `),
      pool.execute(`SELECT COUNT(DISTINCT member_id) AS promo_users FROM promotionrecieve WHERE 1=1 ${af}`),
      pool.execute(`
        SELECT DATE_FORMAT(member_dateregister,'%Y-%m') AS month, COUNT(*) AS members
        FROM member WHERE member_dateregister >= '2025-01-01' ${af} GROUP BY month ORDER BY month
      `),
    ]);

    const m = { ...memberRows[0], avg_topup: avgTopupRows[0].avg_topup, promo_users: promoRows[0].promo_users };
    const total=Number(m.total_members), active=Number(m.active_90d), paying=Number(m.paying_members);
    const line=Number(m.line_connected), promoU=Number(m.promo_users), repeatB=Number(m.repeat_buyers);
    const n26=Number(m.new_2026), n25=Number(m.new_2025);

    const data = {
      objectives: [
        { name:'Grow Active Member Base', name_th:'เพิ่มสมาชิกที่ Active', krs:[
          { name:'90-day active rate', name_th:'Active 90 วัน', current:total>0?Math.round(active/total*100):0, target:35, unit:'%' },
          { name:'New member growth YoY', name_th:'สมาชิกใหม่ YoY', current:n25>0?Math.round((n26-n25)/n25*100):0, target:20, unit:'%' },
          { name:'LINE connectivity', name_th:'เชื่อม LINE', current:total>0?Math.round(line/total*100):0, target:80, unit:'%' },
        ]},
        { name:'Increase Revenue Per Member', name_th:'เพิ่มรายได้ต่อสมาชิก', krs:[
          { name:'Paying member rate', name_th:'อัตราจ่ายเงิน', current:total>0?Math.round(paying/total*100):0, target:15, unit:'%' },
          { name:'Avg topup amount', name_th:'ยอดเติมเฉลี่ย', current:Number(m.avg_topup)||0, target:500, unit:'฿' },
          { name:'Repeat buyer rate', name_th:'ผู้ซื้อซ้ำ', current:paying>0?Math.round(repeatB/paying*100):0, target:60, unit:'%' },
        ]},
        { name:'Improve Engagement', name_th:'เพิ่ม Engagement', krs:[
          { name:'Promotion reach rate', name_th:'รับโปรโมชั่น', current:total>0?Math.round(promoU/total*100):0, target:50, unit:'%' },
          { name:'Activated member rate', name_th:'สมาชิกที่เริ่มใช้งาน', current:total>0?Math.round(active/total*100):0, target:40, unit:'%' },
        ]},
      ],
      monthly_growth: trendRows,
      updated_at: new Date().toISOString(),
    };
    setCache(cacheKey, data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── SWOT ──────────────────────────────────────────────────────────────────────
app.get('/api/swot', async (req, res) => {
  try {
    const fresh = req.query.refresh === '1';
    const hit   = getCache('swot');
    if (hit && !fresh) return res.json({ ...hit, cached: true });

    // Each table scanned once in parallel instead of 9 sequential subqueries
    const [[memberRows], [topupRows], [pointRows], [shopRows], [promoRows]] = await Promise.all([
      pool.execute(`
        SELECT
          COUNT(*) AS total_members,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY) THEN 1 ELSE 0 END) AS active_90d,
          SUM(CASE WHEN member_linetoken IS NOT NULL THEN 1 ELSE 0 END) AS line_connected,
          SUM(CASE WHEN member_lastlogin < DATE_SUB(CURDATE(), INTERVAL 365 DAY) OR member_lastlogin IS NULL THEN 1 ELSE 0 END) AS churned
        FROM member
      `),
      pool.execute(`
        SELECT COUNT(DISTINCT member_id) AS paying_members
        FROM topupmoney
        WHERE topupmoney_notcancel != 'Y' OR topupmoney_notcancel IS NULL
      `),
      pool.execute(`
        SELECT COUNT(DISTINCT member_id) AS activated
        FROM pointhistory WHERE pointhistory_type IN ('add','New member')
      `),
      pool.execute(`
        SELECT
          SUM(CASE WHEN shop_disable IS NULL OR shop_disable != 'Y' THEN 1 ELSE 0 END) AS active_shops,
          SUM(CASE WHEN shop_datestart >= '2025-01-01' THEN 1 ELSE 0 END) AS new_shops_2025
        FROM shop
      `),
      pool.execute(`SELECT COUNT(DISTINCT member_id) AS promo_users FROM promotionrecieve`),
    ]);

    const m = { ...memberRows[0], ...topupRows[0], ...pointRows[0], ...shopRows[0], promo_users: promoRows[0].promo_users };
    const total=Number(m.total_members), active=Number(m.active_90d), paying=Number(m.paying_members);
    const line=Number(m.line_connected), churned=Number(m.churned), activated=Number(m.activated);
    const linePct=total>0?Math.round(line/total*100):0;
    const activePct=total>0?Math.round(active/total*100):0;
    const payingPct=total>0?Math.round(paying/total*100):0;
    const churnPct=total>0?Math.round(churned/total*100):0;
    const actNotConv=activated-paying;
    const newShops=Number(m.new_shops_2025);

    const data = {
      metrics:{ total, active, paying, line, churned, activated, newShops, activeShops:Number(m.active_shops), promoUsers:Number(m.promo_users) },
      strengths:[
        { point:`LINE ${linePct}% connected`, detail_th:`สมาชิก ${line.toLocaleString()} คนเชื่อม LINE — direct marketing ที่แข็งแกร่งและต้นทุนต่ำ`, detail_en:`${line.toLocaleString()} LINE-connected members — strong, low-cost direct marketing channel` },
        { point:`Large member base`, detail_th:`ฐานสมาชิก ${total.toLocaleString()} คน — data asset และ network effect ที่มีคุณค่า`, detail_en:`${total.toLocaleString()} member base — valuable data asset and network effect` },
        { point:`Multi-shop network`, detail_th:`${Number(m.active_shops).toLocaleString()} ร้านค้า — distribution channel ที่กว้างขวาง`, detail_en:`${Number(m.active_shops).toLocaleString()} active shops — wide distribution network` },
      ],
      weaknesses:[
        { point:`Low convert rate ${payingPct}%`, detail_th:`เพียง ${payingPct}% ของสมาชิกจ่ายเงิน — conversion funnel ต้องการการปรับปรุง`, detail_en:`Only ${payingPct}% of members pay — conversion funnel needs improvement` },
        { point:`High churn ${churnPct}%`, detail_th:`${churned.toLocaleString()} สมาชิก inactive >1 ปี — retention strategy ต้องพัฒนา`, detail_en:`${churned.toLocaleString()} members inactive >1 year — retention strategy needs development` },
        { point:`Low active rate ${activePct}%`, detail_th:`เพียง ${activePct}% active ใน 90 วัน — engagement ยังต้องกระตุ้น`, detail_en:`Only ${activePct}% active in 90 days — engagement still needs stimulation` },
      ],
      opportunities:[
        { point:`Act-not-Convert pool`, detail_th:`${actNotConv.toLocaleString()} สมาชิก active แต่ยังไม่จ่าย — pool ROI สูงสุดสำหรับ conversion campaign`, detail_en:`${actNotConv.toLocaleString()} active but non-paying members — highest-ROI conversion campaign pool` },
        { point:`New shop growth +${newShops}`, detail_th:`${newShops} ร้านใหม่ปี 2025 — ขยาย reach ต่อเนื่องนำมาซึ่งสมาชิกใหม่`, detail_en:`${newShops} new shops in 2025 — continuous reach expansion bringing new members` },
        { point:`Promotion upsell`, detail_th:`${Number(m.promo_users).toLocaleString()} ผู้ใช้โปรโมชั่น — โอกาส upgrade tier หรือ upsell premium plan`, detail_en:`${Number(m.promo_users).toLocaleString()} promo users — opportunity to upgrade tiers or upsell premium plans` },
      ],
      threats:[
        { point:`Churn acceleration`, detail_th:`ถ้า inactive rate สูงขึ้นต่อเนื่อง lifetime value ของ member base จะลดลงเรื่อยๆ`, detail_en:`If inactivity grows continuously, the lifetime value of the member base will erode` },
        { point:`Conversion stagnation`, detail_th:`${payingPct}% convert rate ต้องการ push campaign ใหม่ ไม่เช่นนั้นฐานสมาชิกใหญ่จะไม่ translate เป็นรายได้`, detail_en:`${payingPct}% convert rate needs a fresh campaign push — otherwise the large base won't become revenue` },
        { point:`Channel concentration`, detail_th:`พึ่งพา LINE ${linePct}% — ถ้า LINE policy หรือ cost เปลี่ยน จะกระทบ reach ทันที`, detail_en:`${linePct}% LINE dependency — any policy or cost change directly impacts reach` },
      ],
      updated_at: new Date().toISOString(),
    };
    setCache('swot', data);
    res.json({ ...data, cached: false });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});


async function maybeInitSchema() {
  const host = process.env.DB_HOST || 'mariadb';
  const pass = process.env.DB_ROOT_PASSWORD || '';
  const db   = process.env.DB_NAME || 'crm_lab';
  for (let i = 0; i < 30; i++) {
    try {
      const conn = await mysql.createConnection({ host, user: 'root', password: pass, database: db });
      const [rows] = await conn.query("SHOW TABLES LIKE 'member'");
      if (rows.length === 0) {
        console.log('No tables found — importing schema...');
        execSync(`mariadb -h ${host} -u root -p'${pass}' ${db} < /app/schema.sql`, { stdio: 'inherit' });
        console.log('Schema imported.');
      }
      for (const sql of [
        'CREATE INDEX IF NOT EXISTS idx_member_lastlogin    ON member(member_lastlogin)',
        'CREATE INDEX IF NOT EXISTS idx_member_dateregister ON member(member_dateregister)',
        'CREATE INDEX IF NOT EXISTS idx_ph_type_dt          ON pointhistory(pointhistory_type, pointhistory_datetime)',
        'CREATE INDEX IF NOT EXISTS idx_topupmoney_member   ON topupmoney(member_id)',
        'CREATE INDEX IF NOT EXISTS idx_pr_member           ON promotionrecieve(member_id)',
      ]) {
        try { await conn.query(sql); } catch (e) { console.log('Index skip:', e.message); }
      }
      await conn.end();
      return;
    } catch (e) {
      console.log(`DB not ready (${e.message}), retrying...`);
      await new Promise(r => setTimeout(r, 2000));
    }
  }
}

// ── CSV EXPORT HELPERS ────────────────────────────────────────────────────────
function escCsv(v) {
  const s = v == null ? '' : String(v);
  return (s.includes(',') || s.includes('"') || s.includes('\n')) ? `"${s.replace(/"/g, '""')}"` : s;
}
function toCSV(rows) {
  if (!rows.length) return '';
  return Object.keys(rows[0]).join(',') + '\n' + rows.map(r => Object.values(r).map(escCsv).join(',')).join('\n');
}
function sendCSV(res, filename, rows) {
  res.setHeader('Content-Type', 'text/csv; charset=utf-8');
  res.setHeader('Content-Disposition', `attachment; filename="${filename}"`);
  res.send('﻿' + toCSV(rows)); // BOM so Excel opens Thai correctly
}

// ── EXPORT: RFM ───────────────────────────────────────────────────────────────
app.get('/api/export/rfm', async (req, res) => {
  try {
    const af  = agentFilter(req.query.agent);
    const afm = agentFilter(req.query.agent, 'm');
    const [rows] = await pool.execute(`
      SELECT
        m.member_id,
        m.member_name,
        m.member_surname,
        m.member_email3        AS email,
        m.member_linename      AS line_name,
        COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', m.shop_id)) AS shop_name,
        DATE(m.member_dateregister) AS date_register,
        m.member_lastlogin     AS last_login,
        rfm.recency_days,
        rfm.frequency,
        rfm.r_score,
        rfm.f_score,
        CASE
          WHEN rfm.r_score>=4 AND rfm.f_score>=4                              THEN 'Champions'
          WHEN rfm.r_score>=3 AND rfm.f_score>=4                              THEN 'Loyal'
          WHEN rfm.r_score>=4 AND rfm.f_score BETWEEN 2 AND 3                 THEN 'Potential Loyalist'
          WHEN rfm.r_score>=4 AND rfm.f_score=1                               THEN 'New Member'
          WHEN rfm.r_score=3  AND rfm.f_score BETWEEN 2 AND 3                 THEN 'Needs Attention'
          WHEN rfm.r_score<=2 AND rfm.f_score>=3                              THEN 'At Risk'
          WHEN rfm.r_score=1  AND rfm.f_score>=4                              THEN 'Cannot Lose'
          WHEN rfm.r_score<=2 AND rfm.f_score<=2                              THEN 'Hibernating'
          ELSE 'Other'
        END AS segment
      FROM member m
      LEFT JOIN shop s ON m.shop_id = s.shop_id
      JOIN (
        SELECT member_id,
          DATEDIFF(CURDATE(), member_lastlogin) AS recency_days,
          COALESCE(member_report_use_topupmoney_count, 0) AS frequency,
          CASE WHEN DATEDIFF(CURDATE(),member_lastlogin)<=30  THEN 5
               WHEN DATEDIFF(CURDATE(),member_lastlogin)<=90  THEN 4
               WHEN DATEDIFF(CURDATE(),member_lastlogin)<=180 THEN 3
               WHEN DATEDIFF(CURDATE(),member_lastlogin)<=365 THEN 2
               ELSE 1 END AS r_score,
          CASE WHEN COALESCE(member_report_use_topupmoney_count,0)>=5 THEN 5
               WHEN COALESCE(member_report_use_topupmoney_count,0)>=3 THEN 4
               WHEN COALESCE(member_report_use_topupmoney_count,0)>=2 THEN 3
               WHEN COALESCE(member_report_use_topupmoney_count,0)>=1 THEN 2
               ELSE 1 END AS f_score
        FROM member WHERE member_lastlogin IS NOT NULL ${af}
      ) rfm ON m.member_id = rfm.member_id
      WHERE 1=1 ${afm}
      ORDER BY rfm.r_score DESC, rfm.f_score DESC
      LIMIT 100000
    `);
    sendCSV(res, 'rfm_members.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: CHURN ─────────────────────────────────────────────────────────────
app.get('/api/export/churn', async (req, res) => {
  try {
    const afm = agentFilter(req.query.agent, 'm');
    const [rows] = await pool.execute(`
      SELECT
        m.member_id,
        m.member_name,
        m.member_surname,
        m.member_email3        AS email,
        m.member_linename      AS line_name,
        COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', m.shop_id)) AS shop_name,
        m.member_lastlogin     AS last_login,
        DATEDIFF(CURDATE(), m.member_lastlogin) AS days_silent,
        COALESCE(m.member_report_use_topupmoney_count, 0) AS tx_count,
        COALESCE(m.member_point, 0) AS points,
        CASE
          WHEN DATEDIFF(CURDATE(),m.member_lastlogin) BETWEEN 90  AND 180 THEN 'Warning'
          WHEN DATEDIFF(CURDATE(),m.member_lastlogin) BETWEEN 181 AND 365 THEN 'Danger'
          ELSE 'Lost'
        END AS risk_level
      FROM member m
      LEFT JOIN shop s ON m.shop_id = s.shop_id
      WHERE m.member_lastlogin IS NOT NULL
        AND DATEDIFF(CURDATE(), m.member_lastlogin) >= 90 ${afm}
      ORDER BY days_silent ASC
      LIMIT 100000
    `);
    sendCSV(res, 'churn_risk_members.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: CLV ───────────────────────────────────────────────────────────────
app.get('/api/export/clv', async (req, res) => {
  try {
    const afm = agentFilter(req.query.agent, 'm');
    const [spendRows] = await pool.execute(`
      SELECT
        m.member_id,
        m.member_name,
        m.member_surname,
        m.member_email3        AS email,
        m.member_linename      AS line_name,
        COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', m.shop_id)) AS shop_name,
        DATE(m.member_dateregister) AS date_register,
        m.member_lastlogin     AS last_login,
        ROUND(SUM(t.topupmoney_amount), 2) AS total_spend,
        COUNT(t.topupmoney_id) AS tx_count,
        ROUND(AVG(t.topupmoney_amount), 2) AS avg_spend
      FROM member m
      JOIN topupmoney t ON m.member_id = t.member_id
        AND (t.topupmoney_notcancel != 'Y' OR t.topupmoney_notcancel IS NULL)
      LEFT JOIN shop s ON m.shop_id = s.shop_id
      WHERE 1=1 ${afm}
      GROUP BY m.member_id, m.member_name, m.member_surname, m.member_email3,
               m.member_linename, m.shop_id, s.shop_name,
               m.member_dateregister, m.member_lastlogin
      ORDER BY total_spend DESC
      LIMIT 100000
    `);

    // Compute segment thresholds (same logic as /api/clv)
    const sorted = [...spendRows].sort((a, b) => Number(b.total_spend) - Number(a.total_spend));
    const n = sorted.length;
    const p80 = Number(sorted[Math.floor(n * 0.20)]?.total_spend || 0);
    const p50 = Number(sorted[Math.floor(n * 0.50)]?.total_spend || 0);
    const p20 = Number(sorted[Math.floor(n * 0.80)]?.total_spend || 0);

    const rows = spendRows.map(r => {
      const spend = Number(r.total_spend);
      const seg = spend >= p80 ? 'Champions' : spend >= p50 ? 'Loyal' : spend >= p20 ? 'Potential' : 'At Risk';
      return { ...r, clv_segment: seg };
    });

    sendCSV(res, 'clv_members.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: PARETO ────────────────────────────────────────────────────────────
app.get('/api/export/pareto', async (req, res) => {
  try {
    const afm = agentFilter(req.query.agent, 'm');
    const [spendRows] = await pool.execute(`
      SELECT
        m.member_id,
        m.member_name,
        m.member_surname,
        m.member_email3        AS email,
        m.member_linename      AS line_name,
        COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', m.shop_id)) AS shop_name,
        ROUND(SUM(t.topupmoney_amount), 2) AS total_spend
      FROM member m
      JOIN topupmoney t ON m.member_id = t.member_id
        AND (t.topupmoney_notcancel != 'Y' OR t.topupmoney_notcancel IS NULL)
      LEFT JOIN shop s ON m.shop_id = s.shop_id
      WHERE 1=1 ${afm}
      GROUP BY m.member_id, m.member_name, m.member_surname, m.member_email3,
               m.member_linename, m.shop_id, s.shop_name
      ORDER BY total_spend DESC
      LIMIT 100000
    `);

    const totalRev = spendRows.reduce((s, r) => s + Number(r.total_spend), 0);
    let cumRev = 0;
    const rows = spendRows.map((r, i) => {
      cumRev += Number(r.total_spend);
      return {
        rank: i + 1,
        ...r,
        cumulative_revenue: Math.round(cumRev),
        cumulative_pct: totalRev > 0 ? Math.round(cumRev / totalRev * 1000) / 10 : 0,
        top_20pct: i < Math.ceil(spendRows.length * 0.2) ? 'yes' : 'no',
      };
    });

    sendCSV(res, 'pareto_members.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: NPS ───────────────────────────────────────────────────────────────
app.get('/api/export/nps', async (req, res) => {
  try {
    const af = agentFilter(req.query.agent);
    const [memberRows] = await pool.execute(`
      SELECT
        m.member_id,
        m.member_name,
        m.member_surname,
        m.member_email3        AS email,
        m.member_linename      AS line_name,
        COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', m.shop_id)) AS shop_name,
        DATE(m.member_dateregister) AS date_register,
        m.member_lastlogin     AS last_login,
        COALESCE(m.member_report_use_topupmoney_count, 0) AS tx_count
      FROM (
        SELECT member_id, member_name, member_surname, member_email3,
               member_linename, shop_id, member_dateregister, member_lastlogin,
               member_report_use_topupmoney_count
        FROM member
        WHERE member_lastlogin IS NOT NULL ${af}
        ORDER BY member_lastlogin DESC
        LIMIT 100000
      ) m
      LEFT JOIN shop s ON m.shop_id = s.shop_id
    `);

    const ref  = new Date();
    const d90  = new Date(ref); d90.setDate(d90.getDate() - 90);
    const d365 = new Date(ref); d365.setDate(d365.getDate() - 365);

    const rows = memberRows.map(r => {
      const ll = r.last_login ? new Date(r.last_login) : null;
      const tx = Number(r.tx_count);
      let nps_category;
      if (ll && ll >= d90 && tx >= 3)   nps_category = 'Promoter';
      else if (ll && ll >= d90 && tx >= 1) nps_category = 'Passive';
      else if (!ll || ll < d365)         nps_category = 'Detractor';
      else                               nps_category = 'Passive';
      return { ...r, nps_category };
    });

    sendCSV(res, 'nps_members.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});


// ── EXPORT: OKR ───────────────────────────────────────────────────────────────
app.get('/api/export/okr', async (_req, res) => {
  try {
    const [[memberRows], [avgTopupRows], [promoRows]] = await Promise.all([
      pool.execute(`
        SELECT
          COUNT(*) AS total_members,
          SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY) THEN 1 ELSE 0 END) AS active_90d,
          SUM(CASE WHEN member_dateregister >= '2026-01-01' THEN 1 ELSE 0 END) AS new_2026,
          SUM(CASE WHEN member_dateregister >= '2025-01-01' AND member_dateregister < '2026-01-01' THEN 1 ELSE 0 END) AS new_2025,
          SUM(CASE WHEN member_linetoken IS NOT NULL THEN 1 ELSE 0 END) AS line_connected,
          SUM(CASE WHEN COALESCE(member_report_use_topupmoney_count,0) > 0 THEN 1 ELSE 0 END) AS paying_members,
          SUM(CASE WHEN COALESCE(member_report_use_topupmoney_count,0) >= 2 THEN 1 ELSE 0 END) AS repeat_buyers
        FROM member
      `),
      pool.execute(`SELECT ROUND(AVG(topupmoney_amount),0) AS avg_topup FROM topupmoney WHERE topupmoney_notcancel != 'Y' OR topupmoney_notcancel IS NULL`),
      pool.execute(`SELECT COUNT(DISTINCT member_id) AS promo_users FROM promotionrecieve`),
    ]);

    const m = { ...memberRows[0], avg_topup: avgTopupRows[0].avg_topup, promo_users: promoRows[0].promo_users };
    const total=Number(m.total_members), active=Number(m.active_90d), paying=Number(m.paying_members);
    const line=Number(m.line_connected), promoU=Number(m.promo_users), repeatB=Number(m.repeat_buyers);
    const n26=Number(m.new_2026), n25=Number(m.new_2025);

    const krScore = (current, target) => target > 0 ? Math.min(100, Math.round(current / target * 100)) : 0;

    const rows = [
      { objective: 'Grow Active Member Base', kr: '90-day active rate',       current: total>0?Math.round(active/total*100):0,          target: 35,  unit: '%',  score_pct: krScore(total>0?Math.round(active/total*100):0, 35) },
      { objective: 'Grow Active Member Base', kr: 'New member growth YoY',    current: n25>0?Math.round((n26-n25)/n25*100):0,            target: 20,  unit: '%',  score_pct: krScore(n25>0?Math.round((n26-n25)/n25*100):0, 20) },
      { objective: 'Grow Active Member Base', kr: 'LINE connectivity',         current: total>0?Math.round(line/total*100):0,             target: 80,  unit: '%',  score_pct: krScore(total>0?Math.round(line/total*100):0, 80) },
      { objective: 'Increase Revenue Per Member', kr: 'Paying member rate',   current: total>0?Math.round(paying/total*100):0,           target: 15,  unit: '%',  score_pct: krScore(total>0?Math.round(paying/total*100):0, 15) },
      { objective: 'Increase Revenue Per Member', kr: 'Avg topup amount',     current: Number(m.avg_topup)||0,                           target: 500, unit: '฿',  score_pct: krScore(Number(m.avg_topup)||0, 500) },
      { objective: 'Increase Revenue Per Member', kr: 'Repeat buyer rate',    current: paying>0?Math.round(repeatB/paying*100):0,        target: 60,  unit: '%',  score_pct: krScore(paying>0?Math.round(repeatB/paying*100):0, 60) },
      { objective: 'Improve Engagement',          kr: 'Promotion reach rate', current: total>0?Math.round(promoU/total*100):0,            target: 50,  unit: '%',  score_pct: krScore(total>0?Math.round(promoU/total*100):0, 50) },
      { objective: 'Improve Engagement',          kr: 'Activated member rate',current: total>0?Math.round(active/total*100):0,            target: 40,  unit: '%',  score_pct: krScore(total>0?Math.round(active/total*100):0, 40) },
    ];
    sendCSV(res, 'okr_scorecard.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: BCG ───────────────────────────────────────────────────────────────
app.get('/api/export/bcg', async (req, res) => {
  try {
    const afm = agentFilter(req.query.agent, 'm');
    const [shopRows] = await pool.execute(`
      SELECT
        s.shop_id,
        COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', s.shop_id)) AS shop_name,
        COUNT(m.member_id) AS total_members,
        SUM(CASE WHEN m.member_dateregister >= '2025-04-01' THEN 1 ELSE 0 END) AS new_12m,
        SUM(CASE WHEN m.member_dateregister >= '2024-04-01' AND m.member_dateregister < '2025-04-01' THEN 1 ELSE 0 END) AS prev_12m
      FROM shop s
      INNER JOIN member m ON s.shop_id = m.shop_id
      WHERE (s.shop_disable IS NULL OR s.shop_disable != 'Y') ${afm}
      GROUP BY s.shop_id, s.shop_name
      HAVING total_members >= 20
      ORDER BY total_members DESC
      LIMIT 120
    `);

    const total = shopRows.reduce((s, r) => s + Number(r.total_members), 0);
    const avg   = shopRows.length ? total / shopRows.length : 1;

    const rows = shopRows.map(r => {
      const newN  = Number(r.new_12m);
      const prevN = Number(r.prev_12m);
      const growthRate = prevN > 0 ? Math.round((newN - prevN) / prevN * 1000) / 10 : (newN > 0 ? 100 : 0);
      const relShare   = Math.round(Number(r.total_members) / avg * 100) / 100;
      const quadrant   = relShare >= 1
        ? (growthRate >= 0 ? 'Star' : 'Cash Cow')
        : (growthRate >= 0 ? 'Question Mark' : 'Dog');
      return { shop_id: Number(r.shop_id), shop_name: r.shop_name, quadrant, total_members: Number(r.total_members), new_12m: newN, prev_12m: prevN, growth_rate_pct: growthRate, relative_share: relShare };
    });
    sendCSV(res, 'bcg_shops.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: COHORT ────────────────────────────────────────────────────────────
app.get('/api/export/cohort', async (req, res) => {
  try {
    const af = agentFilter(req.query.agent);
    const [rows] = await pool.execute(`
      SELECT
        YEAR(member_dateregister)                                                                       AS cohort_year,
        COUNT(*)                                                                                         AS cohort_size,
        SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 30  DAY) THEN 1 ELSE 0 END)     AS active_30d,
        SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90  DAY) THEN 1 ELSE 0 END)     AS active_90d,
        SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 180 DAY) THEN 1 ELSE 0 END)     AS active_180d,
        SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 365 DAY) THEN 1 ELSE 0 END)     AS active_365d,
        ROUND(SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 30  DAY) THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS retention_30d_pct,
        ROUND(SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90  DAY) THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS retention_90d_pct,
        ROUND(SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 180 DAY) THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS retention_180d_pct,
        ROUND(SUM(CASE WHEN member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 365 DAY) THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS retention_365d_pct
      FROM member
      WHERE member_dateregister IS NOT NULL AND YEAR(member_dateregister) BETWEEN 2019 AND 2026 ${af}
      GROUP BY cohort_year ORDER BY cohort_year
    `);
    sendCSV(res, 'cohort_retention.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: FUNNEL ────────────────────────────────────────────────────────────
app.get('/api/export/funnel', async (req, res) => {
  try {
    const af = agentFilter(req.query.agent);
    const [[s]] = await pool.execute(`
      SELECT
        (SELECT COUNT(*) FROM member WHERE 1=1 ${af}) AS registered,
        (SELECT COUNT(DISTINCT member_id) FROM pointhistory WHERE pointhistory_type IN ('add','New member') ${af}) AS activated,
        (SELECT COUNT(DISTINCT member_id) FROM promotionrecieve WHERE 1=1 ${af}) AS promo_engaged,
        (SELECT COUNT(DISTINCT member_id) FROM topupmoney WHERE (topupmoney_notcancel!='Y' OR topupmoney_notcancel IS NULL) ${af}) AS converted,
        (SELECT COUNT(DISTINCT member_id) FROM member WHERE member_lastlogin >= DATE_SUB(CURDATE(), INTERVAL 90 DAY) ${af}) AS retained
    `);
    const reg=Number(s.registered), act=Number(s.activated), promo=Number(s.promo_engaged), conv=Number(s.converted), ret=Number(s.retained);
    const rows = [
      { stage:'Registered',    count:reg,  conversion_rate_pct:100 },
      { stage:'Activated',     count:act,  conversion_rate_pct:reg>0?+(act/reg*100).toFixed(1):0 },
      { stage:'Promo Engaged', count:promo, conversion_rate_pct:reg>0?+(promo/reg*100).toFixed(1):0 },
      { stage:'Converted',     count:conv, conversion_rate_pct:reg>0?+(conv/reg*100).toFixed(1):0 },
      { stage:'Retained',      count:ret,  conversion_rate_pct:reg>0?+(ret/reg*100).toFixed(1):0 },
    ];
    sendCSV(res, 'funnel_stages.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── EXPORT: TIMEPATTERNS ──────────────────────────────────────────────────────
app.get('/api/export/timepatterns', async (_req, res) => {
  try {
    const [rows] = await pool.execute(`
      SELECT DATE_FORMAT(pointhistory_datetime,'%Y-%m') AS month, COUNT(*) AS events
      FROM pointhistory
      WHERE pointhistory_type = 'add'
        AND pointhistory_datetime IS NOT NULL
        AND pointhistory_datetime >= '2023-01-01'
      GROUP BY month ORDER BY month
    `);
    sendCSV(res, 'timepatterns_monthly.csv', rows);
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

// ── REFERENCE: shop list with member stats ────────────────────────────────────
app.get('/api/reference', async (req, res) => {
  try {
    const afm = agentFilter(req.query.agent, 'm');
    const [rows] = await pool.execute(`
      SELECT
        s.shop_id,
        COALESCE(NULLIF(TRIM(s.shop_name),''), CONCAT('Shop #', s.shop_id)) AS shop_name,
        s.shop_datestart,
        s.shop_contactlink,
        s.shop_type,
        COUNT(m.member_id)                                                                                AS total_members,
        SUM(CASE WHEN m.member_dateregister >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH) THEN 1 ELSE 0 END) AS new_12m,
        SUM(CASE WHEN m.member_dateregister >= DATE_SUB(CURDATE(), INTERVAL 24 MONTH)
                  AND m.member_dateregister <  DATE_SUB(CURDATE(), INTERVAL 12 MONTH) THEN 1 ELSE 0 END) AS prev_12m,
        MAX(m.member_lastlogin)                                                                           AS last_activity
      FROM shop s
      INNER JOIN member m ON s.shop_id = m.shop_id
      WHERE (s.shop_disable IS NULL OR s.shop_disable != 'Y') ${afm}
      GROUP BY s.shop_id, s.shop_name, s.shop_datestart, s.shop_contactlink
      ORDER BY total_members DESC
      LIMIT 500
    `);

    const avg = rows.length ? rows.reduce((s, r) => s + Number(r.total_members), 0) / rows.length : 1;

    const shops = rows.map(r => {
      const total  = Number(r.total_members);
      const newN   = Number(r.new_12m);
      const prevN  = Number(r.prev_12m);
      const growth = prevN > 0 ? Math.round((newN - prevN) / prevN * 1000) / 10 : (newN > 0 ? 100 : 0);
      const rel    = total / avg;
      const quadrant = rel >= 1
        ? (growth >= 0 ? 'star'      : 'cash_cow')
        : (growth >= 0 ? 'question'  : 'dog');
      return {
        shop_id:      Number(r.shop_id),
        shop_name:    r.shop_name,
        date_joined:  r.shop_datestart ? r.shop_datestart.toISOString().slice(0, 10) : null,
        contact:      r.shop_contactlink || null,
        shop_type:    r.shop_type === '1002' ? 'premium' : 'standard',
        total_members: total,
        new_12m:      newN,
        prev_12m:     prevN,
        growth_pct:   growth,
        last_activity: r.last_activity ? r.last_activity.toISOString().slice(0, 10) : null,
      };
    });

    res.json({ shops, total_shops: shops.length, updated_at: new Date().toISOString() });
  } catch (err) { console.error(err); res.status(500).json({ error: err.message }); }
});

async function warmupCache() {
  const paths = ['/api/okr','/api/bcg','/api/rfm','/api/churn','/api/cohort','/api/clv','/api/pareto','/api/nps'];
  for (const path of paths) {
    await new Promise(resolve => {
      http.get({ hostname: 'localhost', port: 3001, path }, res => { res.resume(); resolve(); }).on('error', resolve);
    });
  }
}

maybeInitSchema().then(() => {
  app.listen(3001, () => {
    console.log('API listening on :3001');
    warmupCache();
  });
});
