select 
 v.rok,
 v.prumerna_mzda,
 ((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_mzda,
 v.prumerna_cena_potravin,
 ((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_ceny,
 c.gdp,
 ((c.gdp / (select c1.gdp from t_andrej_slechticky_project_sql_secondary_final c1  where c1.gdp  is not null and c1.country = 'Czech Republic' and c1."year"  = (v.rok - 1))) - 1) * 100 as narust_hdp
from v_andrej_slechticky_prumer_mzdy_ceny v
left join t_andrej_slechticky_project_sql_secondary_final c on v.rok = c."year" and c.country = 'Czech Republic';