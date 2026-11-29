-- Additive, idempotent v3 migration for HourLedger

-- 1. Role column for Seeker vs Poster experience (nullable until user chooses)
ALTER TABLE users ADD COLUMN IF NOT EXISTS app_role TEXT;
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'chk_users_app_role'
  ) THEN
    ALTER TABLE users
      ADD CONSTRAINT chk_users_app_role CHECK (app_role IS NULL OR app_role IN ('SEEKER', 'POSTER'));
  END IF;
END $$;

-- 2. End time on jobs
ALTER TABLE jobs ADD COLUMN IF NOT EXISTS end_at TIMESTAMPTZ;
UPDATE jobs
   SET end_at = COALESCE(scheduled_at, start_at) + (COALESCE(duration, hours) || ' hours')::interval
 WHERE end_at IS NULL;

-- 3. 6-digit OTPs for Check-In and Check-Out alongside QR
ALTER TABLE job_shifts ADD COLUMN IF NOT EXISTS checkin_otp TEXT;
ALTER TABLE job_shifts ADD COLUMN IF NOT EXISTS checkout_otp TEXT;
