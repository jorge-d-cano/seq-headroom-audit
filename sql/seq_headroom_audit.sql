WITH clean_cfg AS (
  SELECT key, CAST(val AS INTEGER) AS limit_val
  FROM toml_config
  WHERE substr(ltrim(raw_line), 1, 1) != '#'
),
audit AS (
  SELECT s.name, (c.limit_val - s.seq) AS headroom
  FROM sqlite_sequence s
  JOIN clean_cfg c ON c.key = s.name
)
SELECT CASE WHEN headroom < 1000 THEN 'low' ELSE 'ok' END AS bucket, COUNT(*) AS total
FROM audit GROUP BY bucket;