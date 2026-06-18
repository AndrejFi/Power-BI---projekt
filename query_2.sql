-- Dotaz za chléb

select 
	t.rok,
	avg(t.payroll_avg_value) payroll_avg,
	t.category_code,
	c."name"  category_code_txt,
	c.price_value,
	c.price_unit,
	t.price_avg_value,
	(avg(t.payroll_avg_value) / t.price_avg_value) pocet_jednotek
from t_andrej_slechticky_project_sql_primary_final t
left join czechia_price_category c on t.category_code = c.code 
where t.category_code = 111301
group by rok, category_code, category_code_txt, price_value, price_unit, price_avg_value
order by rok;

-- Dotaz za mléko

select 
	t.rok,
	avg(t.payroll_avg_value) payroll_avg,
	t.category_code,
	c."name"  category_code_txt,
	c.price_value,
	c.price_unit,
	t.price_avg_value,
	(avg(t.payroll_avg_value) / t.price_avg_value) pocet_jednotek
from t_andrej_slechticky_project_sql_primary_final t
left join czechia_price_category c on t.category_code = c.code 
where t.category_code = 114201
group by rok, category_code, category_code_txt, price_value, price_unit, price_avg_value
order by rok;