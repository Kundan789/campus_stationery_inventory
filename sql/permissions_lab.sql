-- ============================================================
-- permissions_lab.sql
-- Purpose: DCL exercise creating a temporary read-only role,
--          granting and revoking SELECT, and rolling back
-- ============================================================
-- Requires an account with permission to create roles (e.g., postgres).

BEGIN;

CREATE ROLE campus_stationery_reader_demo NOLOGIN;

-- Grant read access and verify (expected: t)
GRANT SELECT ON public.products TO campus_stationery_reader_demo;

SELECT has_table_privilege(
    'campus_stationery_reader_demo',
    'public.products',
    'SELECT'
);

-- Revoke read access and verify (expected: f)
REVOKE SELECT ON public.products FROM campus_stationery_reader_demo;

SELECT has_table_privilege(
    'campus_stationery_reader_demo',
    'public.products',
    'SELECT'
);

-- Roll back to remove the practice role cleanly
ROLLBACK;
