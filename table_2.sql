insert into 
   t_andrej_slechticky_project_sql_secondary_final 
  (
	  country,
	  "year",
	  gdp,
	  population,
	  gini
  )
select 
   e.country country,
   e."year" "year",
   e.gdp gdp,
   e.population population,
   e.gini gini
from economies e 
where country in (select country from countries c where c.continent = 'Europe') and
"year" >= (select min(rok) from t_andrej_slechticky_project_sql_primary_final t)
order by country, "year";