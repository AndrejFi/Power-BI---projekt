select distinct
  t.industry_branch_code,
  cpib.name industry_branch_code_txt,
  t.rok,
  t.payroll_avg_value,
  case 
    when (select distinct t1.payroll_avg_value 
          from t_andrej_slechticky_project_sql_primary_final t1 
          where t1.rok = (t.rok - 1) and t1.industry_branch_code = t.industry_branch_code ) > t.payroll_avg_value 
    then 0 
    else 1 
  end as is_higher
from t_andrej_slechticky_project_sql_primary_final t
left join czechia_payroll_industry_branch cpib on t.industry_branch_code = cpib.code 
order by industry_branch_code_txt, rok;