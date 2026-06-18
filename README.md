# Projekt z SQL

## Vytvoření základních tabulek

### Tabulka t_andrej_slechticky_project_sql_primary_final 

Soubor: ```table_1.sql```

Tabulka sdružuje průměrné mzdy za jednotlivá odvětví, průměrné ceny za jednotlivé kategorie seskupené za jednotlivé roky. Data jsou seřazená za jednotlivé roky.

```sql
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
	order by cp.payroll_year
```

Spojením dat z ostatních tabulek je možné vybrat další informace například takto:

```sql
select 
t.rok,
t.industry_branch_code,
cpib."name"  industry_branch_code_txt,
t.payroll_avg_value ,
t.category_code ,
cpc."name" category_code_txt,
t.price_avg_value 
from t_andrej_slechticky_project_sql_primary_final t
left join czechia_payroll_industry_branch cpib on t.industry_branch_code = cpib.code 
left join czechia_price_category cpc on t.category_code = cpc.code
```

### Tabulka t_andrej_slechticky_project_sql_secondary_final 

Soubor: ```table_2.sql```

Tabulka sdružuje data (HDP, populace, gini) za jednotlivé evropské země v jednotlivých letech.

```sql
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
order by country, "year"
```

Všechna data seřazená podle země a poté roku z nové tabulky lze zobrazit tímto dotazem:

```sql
select * from t_andrej_slechticky_project_sql_secondary_final taspssf order by country, year
```

## Výzkumné otázky

### Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?

Soubor: ```query_1.sql```

```sql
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
order by industry_branch_code_txt, rok
```

Z výsledků vyplývá, že ve velkém počtu odvětví existuje meziroční pokles. Nejvíckrát meziročně klesaly mzdy v odvětví **Těžba a dobývání** nebo **Ubytování, stravování a pohostinství**. Tento pokles se nejčastěji vyskytuje kolem roků 2009 a 2010, poté kolem roku 2013 a na závěr sledovaného období 2021.

### Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období v dostupných datech cen a mezd?

Soubor: ```query_2.sql```

**Výsledky za chléb**

```sql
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
order by rok
```

|Rok|Průměrná mzda|Průměrná cena za jednotku|Počet jednotek|
|---|---|---|---|
|2006|20 753,78 Kč|16,12 Kč|1287,16|
|2018|32 535,85 Kč|24.24 Kč|1342,32|

**Výsledky za mléko**

```sql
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
order by rok
```

|Rok|Průměrná mzda|Průměrná cena za jednotku|Počet jednotek|
|---|---|---|---|
|2006|20 753,78 Kč|14,44 Kč|1437,46|
|2018|32 535,85 Kč|19,81 Kč|1641,77|

### Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší percentuální meziroční nárůst)?

Soubor: ```query_3.sql```

**Nárust za jednotlivé roky**

```sql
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
```

**Kumulativní nárust za jednotlivé kategorie zboží** 

```sql
select 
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
order by celkovy_narust 
```

Ve sledovaném období dokonce u některých kategorií cena klesla (**Cukr krystalový** a **Rajská jablka červená kulatá**). Poté nejpomaleji rostla cena **Jakostní víno bílé** ale tato kategorie byla sledována pouze 4 roky. Po celé období nejpomaleji rozsla cena u kategorie **Banány žluté**.

### Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd (větší než 10 %)?

Soubor: ```query_4.sql```

**Nejprve jsem vytvořil view pro průměrné mzdy a průměrné ceny:**

```sql
create view v_andrej_slechticky_prumer_mzdy_ceny as
select distinct
   t.rok,
   avg(t.payroll_avg_value) prumerna_mzda,
   avg(t.price_avg_value) prumerna_cena_potravin
   from t_andrej_slechticky_project_sql_primary_final t
group by t.rok
having avg(t.price_avg_value) is not null
order by rok
```

**Zde je dotaz na výpis nárustů za jednotlivé roky:**

```sql
select 
 v.rok,
 v.prumerna_mzda,
 ((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_mzda,
 v.prumerna_cena_potravin,
 ((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_ceny
 from v_andrej_slechticky_prumer_mzdy_ceny v
```

**Vyhodnocení výrazu**

```sql
select 
 v.rok,
 v.prumerna_mzda,
 ((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_mzda,
 v.prumerna_cena_potravin,
 ((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_ceny
 from v_andrej_slechticky_prumer_mzdy_ceny v
 where 
 ((((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100) - (((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100)) > 10
```
Z výsledku posledního dotazu vyplývá, že v žádném roce nebyl růst cen výrazně vyšší než růst cen.

### Má výška HDP vliv na změny ve mzdách a cenách potravin? Neboli, pokud HDP vzroste výrazněji v jednom roce, projeví se to na cenách potravin či mzdách ve stejném nebo následujícím roce výraznějším růstem?

Soubor: ```query_5.sql```

Zde je dotaz, který zjistí růsty průměrných mezd, cen a HDP za jednotlivé roky

```sql
select 
 v.rok,
 v.prumerna_mzda,
 ((v.prumerna_mzda  / (select v1.prumerna_mzda from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_mzda  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_mzda,
 v.prumerna_cena_potravin,
 ((v.prumerna_cena_potravin  / (select v1.prumerna_cena_potravin from v_andrej_slechticky_prumer_mzdy_ceny v1 where v1.prumerna_cena_potravin  is not null and  v1.rok = (v.rok - 1))) - 1) * 100 as narust_ceny,
 c.gdp,
 ((c.gdp / (select c1.gdp from t_andrej_slechticky_project_sql_secondary_final c1  where c1.gdp  is not null and c1.country = 'Czech Republic' and c1."year"  = (v.rok - 1))) - 1) * 100 as narust_hdp
from v_andrej_slechticky_prumer_mzdy_ceny v
left join t_andrej_slechticky_project_sql_secondary_final c on v.rok = c."year" and c.country = 'Czech Republic'
```

**Růst za jednotlivé roky**

![Růst dat za jednotlivé roky](rust_dat_po_roce.png)

- Růst mezd a HDP často koreluje, zejména v letech 2007–2008 a 2015–2018, kdy oba ukazatele rostly současně.
- Ceny potravin se chovají nezávisleji – například v roce 2017 prudce vzrostly, i když růst HDP byl mírnější než v roce 2015.
- Rok 2009 je výjimečný – všechny tři ukazatele zaznamenaly pokles, což odpovídá globální finanční krizi.

**Kumulativní růst za roky**

![Kumulativní růst za jednotlivé roky](kumulativni_rust_dat_po_roce.png)

- Mzdy rostly rychleji než ceny potravin, což může naznačovat zlepšení kupní síly obyvatel.
- HDP rostlo pomaleji, což může být důsledkem ekonomických výkyvů, zejména po roce 2008.
- Kumulativní růst ukazuje, že dlouhodobě mzdy překonaly inflaci cen potravin, což je pozitivní signál pro spotřebitele.