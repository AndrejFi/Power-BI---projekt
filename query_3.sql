-- Nárust za jednotlivé roky

select distinct
	t.category_code,
	c."name"  category_code_txt,
	t.rok,
	t.price_avg_value,
	((t.price_avg_value / (select distinct t1.price_avg_value from t_andrej_slechticky_project_sql_primary_final t1 where t1.price_avg_value is not null and t1.category_code  = t.category_code  and t1.rok = (t.rok -1))) - 1) * 100 as narust
from t_andrej_slechticky_project_sql_primary_final t
left join czechia_price_category c on t.category_code = c.code 
where t.price_avg_value is not null
order by category_code_txt, rok;

-- Kumulativní nárust za jednotlivé kategorie zboží

elect 
tc.category_code,
tc.category_code_txt,
count(tc.rok) pocet_let,
sum(tc.narust) celkovy_narust
from (
	select distinct
		t.category_code,
		c."name"  category_code_txt,
		t.rok,
		t.price_avg_value,
		((t.price_avg_value / (select distinct t1.price_avg_value from t_andrej_slechticky_project_sql_primary_final t1 where t1.price_avg_value is not null and t1.category_code  = t.category_code  and t1.rok = (t.rok -1))) - 1) * 100 as narust
	from t_andrej_slechticky_project_sql_primary_final t
	left join czechia_price_category c on t.category_code = c.code 
	where t.price_avg_value is not null
	order by category_code_txt, rok
) tc 
group by tc.category_code, tc.category_code_txt
order by celkovy_narust;