
-- =====================================================
-- SecurityCheckDB
-- Stage A - Database Deletion
-- Drop Tables Script
-- =====================================================

-- Drop tables in reverse order of dependencies

DROP TABLE IF EXISTS SECURITY_INCIDENTS;

DROP TABLE IF EXISTS SECURITY_CHECKS;

DROP TABLE IF EXISTS TRAVEL_DOCUMENTS;

DROP TABLE IF EXISTS PASSENGERS;

DROP TABLE IF EXISTS SECURITY_CHECKPOINTS;

DROP TABLE IF EXISTS SECURITY_STAFF;

-- =====================================================
-- END OF DROP TABLES SCRIPT
-- =====================================================
