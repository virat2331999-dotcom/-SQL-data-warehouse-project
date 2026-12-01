
USE Bronze;

DROP PROCEDURE IF EXISTS bronze_status;

DELIMITER //

CREATE PROCEDURE bronze_status()
BEGIN

    -- Declare variables
    DECLARE batch_start_time DATETIME;
    DECLARE batch_end_time DATETIME;

    -- Error handler
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'An error occurred in Bronze process' AS error_message;
    END;

    -- Record batch start time
    SET batch_start_time = NOW();

    -- Display status
    SELECT 'Starting Bronze Layer process' AS status;

    -- Your CSV loading is performed separately
    -- through load_bronze.sql

    -- Record batch end time
    SET batch_end_time = NOW();

    -- Display completion status and duration
    SELECT
        'Bronze process completed' AS status,
        TIMESTAMPDIFF(
            SECOND,
            batch_start_time,
            batch_end_time
        ) AS duration_seconds;

END //

DELIMITER ;
