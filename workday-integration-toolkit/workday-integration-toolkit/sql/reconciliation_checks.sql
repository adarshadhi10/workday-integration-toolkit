-- Workday Integration Cross-System SQL Reconciliation Suite
-- Compatible with PostgreSQL / Oracle (ANSI SQL)
-- Purpose: Prevent duplicate batch loads, verify row counts, and audit HR deltas

-- 1. Pre-Commit Idempotency Check: Detect Duplicate Employee_IDs in Staging Batch
SELECT
    batch_id,
    employee_id,
    COUNT(*) AS duplicate_count
FROM stg_workday_workers
WHERE batch_id = :current_batch_id
GROUP BY batch_id, employee_id
HAVING COUNT(*) > 1;

-- 2. Staging vs. Target Active Headcount Reconciliation
SELECT
    (SELECT COUNT(*) FROM stg_workday_workers WHERE batch_id = :current_batch_id AND status = 'ACTIVE') AS staging_active_count,
    (SELECT COUNT(*) FROM dim_hr_workers WHERE status = 'ACTIVE') AS target_active_count,
    (SELECT COUNT(*) FROM stg_workday_workers WHERE batch_id = :current_batch_id AND status = 'ACTIVE')
      - (SELECT COUNT(*) FROM dim_hr_workers WHERE status = 'ACTIVE') AS headcount_variance;

-- 3. Delta Detection: New Hires, Cost Center Transfers, and Terminations
SELECT
    COALESCE(s.employee_id, t.employee_id) AS employee_id,
    CASE
        WHEN t.employee_id IS NULL THEN 'NEW_HIRE'
        WHEN s.employee_id IS NULL THEN 'MISSING_IN_FEED'
        WHEN s.status <> t.status THEN 'STATUS_CHANGE'
        WHEN s.cost_center_code <> t.cost_center_code THEN 'COST_CENTER_TRANSFER'
        ELSE 'NO_CHANGE'
    END AS change_type,
    t.cost_center_code AS previous_cost_center,
    s.cost_center_code AS new_cost_center,
    t.status AS previous_status,
    s.status AS new_status
FROM stg_workday_workers s
FULL OUTER JOIN dim_hr_workers t
    ON s.employee_id = t.employee_id
WHERE s.batch_id = :current_batch_id
  AND (
      t.employee_id IS NULL
      OR s.employee_id IS NULL
      OR s.status <> t.status
      OR s.cost_center_code <> t.cost_center_code
  );

-- 4. Exception Audit Query: Flag Missing Mandatory Attributes Before Downstream Sync
SELECT
    batch_id,
    employee_id,
    full_name,
    CASE
        WHEN work_email IS NULL OR work_email = 'NOT_PROVISIONED' THEN 'MISSING_WORK_EMAIL'
        WHEN cost_center_code IS NULL THEN 'MISSING_COST_CENTER'
        ELSE 'VALID'
    END AS validation_error
FROM stg_workday_workers
WHERE batch_id = :current_batch_id
  AND (
      work_email IS NULL
      OR work_email = 'NOT_PROVISIONED'
      OR cost_center_code IS NULL
  );
