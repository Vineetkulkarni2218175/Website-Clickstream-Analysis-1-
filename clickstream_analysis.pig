-- Website Clickstream Analysis using Apache Pig
-- Dataset: data/clickstream.csv (synthetic demonstration data)
-- Run from the project root after uploading data to HDFS.

logs = LOAD '/user/hadoop/clickstream/clickstream.csv'
    USING PigStorage(',')
    AS (timestamp:chararray, user_id:chararray, page:chararray,
        status_code:int, bytes:long, referrer:chararray,
        browser:chararray);

-- Remove CSV header row.
data = FILTER logs BY timestamp != 'timestamp';

-- 1. Most visited pages.
by_page = GROUP data BY page;
page_visits = FOREACH by_page
    GENERATE group AS page, COUNT(data) AS visits;
top_pages = ORDER page_visits BY visits DESC;
STORE top_pages INTO 'output/page_visits' USING PigStorage(',');

-- 2. HTTP status-code distribution.
by_status = GROUP data BY status_code;
status_counts = FOREACH by_status
    GENERATE group AS status_code, COUNT(data) AS requests;
STORE status_counts INTO 'output/status_counts' USING PigStorage(',');

-- 3. Error counts (HTTP status codes >= 400).
errors = FILTER data BY status_code >= 400;
by_error = GROUP errors BY status_code;
error_counts = FOREACH by_error
    GENERATE group AS status_code, COUNT(errors) AS errors;
STORE error_counts INTO 'output/error_counts' USING PigStorage(',');

-- 4. Browser share.
by_browser = GROUP data BY browser;
browser_counts = FOREACH by_browser
    GENERATE group AS browser, COUNT(data) AS requests;
browser_sorted = ORDER browser_counts BY requests DESC;
STORE browser_sorted INTO 'output/browser_share' USING PigStorage(',');

-- 5. Traffic sources.
by_referrer = GROUP data BY referrer;
referrer_counts = FOREACH by_referrer
    GENERATE group AS referrer, COUNT(data) AS visits;
referrer_sorted = ORDER referrer_counts BY visits DESC;
STORE referrer_sorted INTO 'output/traffic_sources' USING PigStorage(',');

-- 6. Total bytes transferred.
total_bytes = FOREACH (GROUP data ALL)
    GENERATE SUM(data.bytes) AS bytes_transferred;
STORE total_bytes INTO 'output/total_bytes' USING PigStorage(',');

-- 7. Hourly traffic. Timestamp format expected: yyyy-MM-dd HH:mm:ss.
with_hour = FOREACH data GENERATE
    (int)SUBSTRING(timestamp, 11, 13) AS hour,
    page;
by_hour = GROUP with_hour BY hour;
hourly_visits = FOREACH by_hour
    GENERATE group AS hour, COUNT(with_hour) AS visits;
hourly_sorted = ORDER hourly_visits BY hour ASC;
STORE hourly_sorted INTO 'output/hourly_traffic' USING PigStorage(',');
