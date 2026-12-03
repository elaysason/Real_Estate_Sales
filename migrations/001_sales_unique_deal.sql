-- Prevent duplicate sales when a city is re-fetched after a partial failure.
-- Requires PostgreSQL 15+ (NULLS NOT DISTINCT, since parcel_num may be NULL).
BEGIN;

-- Block concurrent writes so no duplicate slips in between dedupe and constraint.
LOCK TABLE public.sales IN SHARE ROW EXCLUSIVE MODE;

-- Remove existing duplicates, keeping the lowest id.
DELETE FROM public.sales s
USING public.sales d
WHERE s.asset_id = d.asset_id
  AND s.parcel_num IS NOT DISTINCT FROM d.parcel_num
  AND s.sale_date = d.sale_date
  AND s.amount = d.amount
  AND s.id > d.id;

ALTER TABLE public.sales
    ADD CONSTRAINT sales_unique_deal
    UNIQUE NULLS NOT DISTINCT (asset_id, parcel_num, sale_date, amount);

COMMIT;
