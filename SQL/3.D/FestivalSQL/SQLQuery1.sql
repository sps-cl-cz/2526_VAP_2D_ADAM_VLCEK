-- 1)
create or alter view v01_otravy_pacienti as
select
	id_hlaseni,
	id_navstevnika,
	cas_prichodu,
	zavaznost
from zdravotni_hlaseni where
	diagnoza like 'otrava%' and
	(zavaznost = 'stredni' or zavaznost = 'tezka')
go

-- 2)
create or alter view v02_casove_okno_epidemie as
select
	count(*) pocet_pripadu,
	min(cas_prichodu) prvni_prichod,
	max(cas_prichodu) posledni_prichod
from v01_otravy_pacienti;
go

-- 3)
create or alter view v03_audit_naramku as
select
	n.id_navstevnika,
	jmeno,
	prijmeni,
	id_naramku,
	kod_naramku,
	stav 
from
	navstevnici n full outer join naramky nar on n.id_navstevnika = nar.id_navstevnika
	where id_naramku is null or n.id_navstevnika is null
go

-- 4)
create or alter view v04_nakupy_v_inkubacni_dobe as
select
	v.id_navstevnika,
	p.id_jidla,
	j.id_stanku,
	p.cas_platby,
	v.cas_prichodu,
	p.mnozstvi,
	DATEDIFF(MINUTE, cas_platby, cas_prichodu) as inkubacni_doba_min
from v01_otravy_pacienti v
	inner join naramky n on v.id_navstevnika = n.id_navstevnika
	inner join platby p on n.id_naramku = p.id_naramku
	inner join jidla j on p.id_jidla = j.id_jidla
where j.kategorie in ('hlavni', 'snack')
	and DATEDIFF(MINUTE, cas_platby, cas_prichodu) BETWEEN 120 AND 360
go

-- 5)
create or alter view v05_top_podezrela_jidla as
select top 5
	v.id_jidla,
	j.nazev as nazev_jidla,
	s.nazev as nazev_stanku,
	COUNT(DISTINCT id_navstevnika) as pocet_nemocnych,
	AVG(CAST(inkubacni_doba_min AS DECIMAL(10, 2))) as prumerna_inkubace_min
from v04_nakupy_v_inkubacni_dobe v
	inner join jidla j on v.id_jidla = j.id_jidla
	inner join stanky s on v.id_stanku = s.id_stanku
group by v.id_jidla, j.nazev, s.nazev
order by COUNT(DISTINCT id_navstevnika) desc, v.id_jidla asc
go

-- 6)
create or alter view v06_rizikove_stanky as
select
	s.id_stanku,
	s.nazev as nazev_stanku,
	s.zona,
	COUNT(DISTINCT id_navstevnika) as pocet_nemocnych,
	sum(v.mnozstvi) as celkem_porci
from v04_nakupy_v_inkubacni_dobe v
	inner join stanky s on v.id_stanku = s.id_stanku
group by s.id_stanku, s.nazev, s.zona
having COUNT(DISTINCT id_navstevnika) >= 10
go

-- 7)
create or alter view v07_bezpecne_stanky as
select
	s.id_stanku,
	s.nazev as nazev_stanku,
	s.zona
from v06_rizikove_stanky r
	right join stanky s on r.id_stanku = s.id_stanku
where r.id_stanku is null
go

-- 8)
create or alter view v08_nadprumerna_jidla as
select
	v.id_jidla,
	j.nazev as nazev_jidla,
	v.id_stanku,
	COUNT(DISTINCT id_navstevnika) as pocet_nemocnych
from v04_nakupy_v_inkubacni_dobe v
	inner join v06_rizikove_stanky r on v.id_stanku = r.id_stanku
	inner join jidla j on v.id_jidla = j.id_jidla
group by v.id_jidla,j.nazev, v.id_stanku
having COUNT(DISTINCT id_navstevnika) > (
select avg(cast(t.pocet as float))
from (select COUNT(DISTINCT v2.id_navstevnika) as pocet
from v04_nakupy_v_inkubacni_dobe v2
	inner join v06_rizikove_stanky r2 on v2.id_stanku = r2.id_stanku
group by v2.id_jidla,v2.id_stanku)t)
go

-- 9)
create or alter view v09_spolecna_surovina as
select
	su.id_suroviny,
	su.nazev as nazev_suroviny,
	su.kategorie,
	su.max_teplota_c,
	COUNT(DISTINCT v.id_jidla) as pocet_jidel
from v08_nadprumerna_jidla v
	inner join receptury re on v.id_jidla = re.id_jidla
	inner join suroviny su on re.id_suroviny = su.id_suroviny
group by su.id_suroviny, su.nazev, su.kategorie, su.max_teplota_c
having COUNT(DISTINCT v.id_jidla) = (SELECT COUNT(*) FROM v08_nadprumerna_jidla)
go
select * from v09_spolecna_surovina