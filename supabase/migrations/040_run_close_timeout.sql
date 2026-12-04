-- ─── closing a run gets more than the API's eight seconds ───────────────────
-- Auchan failed to close three nights running (2026-11-30 to 12-02): "canceling
-- statement due to statement timeout". The crawl had imported ~41,000 products;
-- what ran out was the sweep inside catalog_run_complete(), which reads every
-- listing of the shop while the other shops are still importing. A run that
-- cannot close sweeps nothing and reads red.
--
-- PostgREST applies a function's statement_timeout in place of the role's 8 s
-- (as for catalog_match_groups in 033). 003 carries the same clause, so
-- replaying it does not take this away.
alter function public.catalog_run_complete(uuid, boolean) set statement_timeout = '120s';

-- pg_cron logs every run and never trims the log: a week is enough to see why a
-- job failed. cron.schedule replaces a job of the same name.
select cron.schedule('catalog-cron-log-trim', '51 0 * * *',
  $$delete from cron.job_run_details where end_time < now() - interval '7 days'$$);
