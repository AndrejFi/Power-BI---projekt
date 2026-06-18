insert into t_andrej_slechticky_project_sql_primary_final (
    rok, 
    industry_branch_code,
    payroll_avg_value,
    category_code,
    price_avg_value
) select 
	    cp.payroll_year rok,
		cp.industry_branch_code,
	    avg(cp.value) payroll_avg_value,
	    cp2.category_code,
	    avg(cp2.value) price_avg_value
	from czechia_payroll cp 
	left join czechia_price cp2 on cp.payroll_year = EXTRACT(year from cp2.date_from) 
	where cp.value_type_code = 5958 
		and cp.industry_branch_code is not null
	group by cp.payroll_year, cp.industry_branch_code, category_code
	order by cp.payroll_year;