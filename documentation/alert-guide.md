# Alert operation and free fallback
Eight saved searches (DET-001 through DET-008) are installed in web_security_lab. Exact SPL, cron schedules, trigger conditions, severity and throttling are in splunk/configurations/savedsearches.conf.

Each runs every five minutes, staggered by detection ID to reduce concurrent load. Search window is the latest five minutes; a nonzero result triggers a locally tracked alert. Suppression is five minutes per src_ip. No email, webhook or third-party action is configured. Investigate with the corresponding rule guide and raw events.

Because each search window starts at its dispatch boundary, rolling thresholds near that boundary can undercount activity. This is a demonstration, not a production scheduling strategy. A production design should add lookback overlap, event-time watermarking and deduplication.

## Trial and Free
The active license was verified as the Enterprise download trial, 500 MB/day, expiring 24 January 2027 at 17:58 IST. Splunk explicitly warned that scheduled searches will stop after trial expiration. Do not assume Enterprise Security is installed or required.

With Splunk Free, use the dashboard and manually run the eight .spl files in the Web Security Lab search context immediately after generating a batch. For historical data, replace earliest=-5m with the desired time bounds. Run the local validation script if the account/API configuration permits it; it does not depend on scheduled searches. The installer detects an active Free group and sets is_scheduled=0.

[Official Splunk Free limitations](https://help.splunk.com/en/data-management/splunk-enterprise-admin-manual/10.6/configure-splunk-licenses/about-splunk-free).
