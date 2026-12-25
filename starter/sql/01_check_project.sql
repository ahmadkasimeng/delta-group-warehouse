-- 01_check_project.sql · run once; then SELECT * FROM check_project(); after your warehouse.sql. It counts only: passed or not done yet.
CREATE OR REPLACE FUNCTION delta_raw.check_project() RETURNS TABLE (check_name text, result text) LANGUAGE plpgsql AS $$
DECLARE n bigint; s numeric;
BEGIN
  check_name := 'dim_date has 730 rows'; BEGIN EXECUTE 'SELECT count(*) FROM delta_dw.dim_date' INTO n; result := CASE WHEN n = 730 THEN 'passed' ELSE 'not done yet' END; EXCEPTION WHEN OTHERS THEN result := 'not done yet'; END; RETURN NEXT;
  check_name := 'dim_product has 4 rows'; BEGIN EXECUTE 'SELECT count(*) FROM delta_dw.dim_product' INTO n; result := CASE WHEN n = 4 THEN 'passed' ELSE 'not done yet' END; EXCEPTION WHEN OTHERS THEN result := 'not done yet'; END; RETURN NEXT;
  check_name := 'dim_customer has 26 versions'; BEGIN EXECUTE 'SELECT count(*) FROM delta_dw.dim_customer' INTO n; result := CASE WHEN n = 26 THEN 'passed' ELSE 'not done yet' END; EXCEPTION WHEN OTHERS THEN result := 'not done yet'; END; RETURN NEXT;
  check_name := 'fact_sales has 1099 rows and 59,408.01'; BEGIN EXECUTE 'SELECT count(*), sum(net_amount) FROM delta_dw.fact_sales' INTO n, s; result := CASE WHEN n = 1099 AND s = 59408.01 THEN 'passed' ELSE 'not done yet' END; EXCEPTION WHEN OTHERS THEN result := 'not done yet'; END; RETURN NEXT;
  check_name := 'fact_returns has 97 rows and 2,762.13'; BEGIN EXECUTE 'SELECT count(*), sum(refund_amount) FROM delta_dw.fact_returns' INTO n, s; result := CASE WHEN n = 97 AND s = 2762.13 THEN 'passed' ELSE 'not done yet' END; EXCEPTION WHEN OTHERS THEN result := 'not done yet'; END; RETURN NEXT;
  check_name := 'every fact link is a foreign key (8 in all)'; BEGIN EXECUTE 'SELECT count(*) FROM pg_constraint c JOIN pg_class t ON t.oid = c.conrelid JOIN pg_namespace ns ON ns.oid = t.relnamespace WHERE ns.nspname = ''delta_dw'' AND c.contype = ''f''' INTO n; result := CASE WHEN n = 8 THEN 'passed' ELSE 'not done yet' END; EXCEPTION WHEN OTHERS THEN result := 'not done yet'; END; RETURN NEXT;
  check_name := 'the view kpi_slice has the 8 KPIs of the brief'; BEGIN EXECUTE 'SELECT count(*) FROM delta_dw.kpi_slice' INTO n; result := CASE WHEN n >= 8 THEN 'passed' ELSE 'not done yet' END; EXCEPTION WHEN OTHERS THEN result := 'not done yet'; END; RETURN NEXT;
END $$;
