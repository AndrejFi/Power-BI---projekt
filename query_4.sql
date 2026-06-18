-- Vytvoření view

create view v_andrej_slechticky_prumer_mzdy_ceny as
select distinct
   t.rok,
   avg(t.payroll_avg_value) prumerna_mzda,
   avg(t.price_avg_value) prumerna_cena_potravin
   from t_andrej_slechticky_project_sql_primary_final t
group by t.rok
having avg(t.price_avg_value) is not null
order by rok;

-- Výpis nárustů za jednotlivé roky

select 
 v.rok,
 v.prumerna_mzda,
 ((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_mzda,
 v.prumerna_cena_potravin,
 ((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_ceny
 from v_andrej_slechticky_prumer_mzdy_ceny v;

 -- Vyhodnocení výrazu

 select 
 v.rok,
 v.prumerna_mzda,
 ((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_mzda,
 v.prumerna_cena_potravin,
 ((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_ceny
 from v_andrej_slechticky_prumer_mzdy_ceny v
 where 
 ((((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100) - (((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100)) > 10;