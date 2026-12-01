--1 ukol
select id_hlaseni, cas_hlaseni, kategorie, popis
from bezpecnostni_hlaseni
where zavaznost = 'kriticka'
  and popis like '%export%'
order by cas_hlaseni asc, id_hlaseni asc;

--2 ukol
select top 5 id_logu, id_souboru, cas_akce, ip_adresa, preneseno_mb
from logy_stahovani
where akce = 'stazeni'
  and cas_akce between '2026-05-14 00:00:00' and '2026-05-14 23:59:59'
order by preneseno_mb desc, id_logu asc;

--3 ukol
select p.id_projektu, s.id_souboru, s.nazev_souboru, s.velikost_mb
from soubory s
inner join projekty p on s.id_projektu = p.id_projektu
where s.klasifikace = 'prisne_tajne'
  and p.nazev = 'HELIOS'
order by s.id_souboru asc;

--4 ukol
select s.id_souboru, s.nazev_souboru, l.cas_akce, l.preneseno_mb
from logy_stahovani l
inner join soubory s on l.id_souboru = s.id_souboru
inner join projekty p on s.id_projektu = p.id_projektu
where l.akce = 'stazeni'
  and s.klasifikace = 'prisne_tajne'
  and p.nazev = 'HELIOS'
  and l.ip_adresa = '10.50.99.42'
  and l.cas_akce between '2026-05-14 00:00:00' and '2026-05-14 23:59:59'
order by s.id_souboru asc, l.cas_akce asc;

--5 ukol
select l.cas_akce, z.id_zamestnance, z.jmeno, z.prijmeni, o.nazev, s.nazev_souboru, l.preneseno_mb
from logy_stahovani l
inner join soubory s on l.id_souboru = s.id_souboru
inner join projekty p on s.id_projektu = p.id_projektu
inner join zamestnanci z on l.id_zamestnance = z.id_zamestnance
inner join oddeleni o on z.id_oddeleni = o.id_oddeleni
where l.akce = 'stazeni'
  and s.klasifikace = 'prisne_tajne'
  and p.nazev = 'HELIOS'
  and l.ip_adresa = '10.50.99.42'
  and l.cas_akce between '2026-05-14 00:00:00' and '2026-05-14 23:59:59'
order by l.cas_akce asc;

--6 ukol
select z.id_zamestnance, z.jmeno, z.prijmeni,
       min(pb.cas_pristupu) as prvni_pruchod,
       max(pb.cas_pristupu) as posledni_pruchod
from zamestnanci z
inner join cipove_karty c on z.id_zamestnance = c.id_zamestnance
inner join pristupy_budova pb on c.id_karty = pb.id_karty
where z.id_zamestnance = 14
  and pb.povoleno = 1
  and pb.cas_pristupu between '2026-05-14 00:00:00' and '2026-05-14 23:59:59'
group by z.id_zamestnance, z.jmeno, z.prijmeni;

--7 ukol
select o.id_oddeleni, o.nazev,
       count(*) as pocet_stazeni,
       sum(l.preneseno_mb) as celkem_mb,
       avg(l.preneseno_mb) as prumer_mb
from oddeleni o
inner join zamestnanci z on o.id_oddeleni = z.id_oddeleni
inner join logy_stahovani l on z.id_zamestnance = l.id_zamestnance
inner join soubory s on l.id_souboru = s.id_souboru
where l.akce = 'stazeni' and s.klasifikace = 'prisne_tajne'
group by o.id_oddeleni, o.nazev
having count(*) > 10 and sum(l.preneseno_mb) > 1000
order by celkem_mb desc, o.id_oddeleni asc;

--8 ukol
select z.id_zamestnance, z.jmeno, z.prijmeni, sum(l.preneseno_mb) as celkem_tajne_mb
from zamestnanci z
inner join logy_stahovani l on z.id_zamestnance = l.id_zamestnance
inner join soubory s on l.id_souboru = s.id_souboru
where z.id_oddeleni in (1, 2, 3)
  and l.akce = 'stazeni'
  and s.klasifikace = 'prisne_tajne'
group by z.id_zamestnance, z.jmeno, z.prijmeni
having sum(l.preneseno_mb) > (
    select avg(t.soucet)
    from (
        select sum(l2.preneseno_mb) as soucet
        from zamestnanci z2
        inner join logy_stahovani l2 on z2.id_zamestnance = l2.id_zamestnance
        inner join soubory s2 on l2.id_souboru = s2.id_souboru
        where z2.id_oddeleni in (1, 2, 3)
          and l2.akce = 'stazeni'
          and s2.klasifikace = 'prisne_tajne'
        group by z2.id_zamestnance) t) order by celkem_tajne_mb desc, z.id_zamestnance asc;

--9 ukol
select distinct z.id_zamestnance, z.jmeno, z.prijmeni, z.pozice
from zamestnanci z
inner join logy_stahovani l on z.id_zamestnance = l.id_zamestnance
inner join soubory s on l.id_souboru = s.id_souboru
left join prirazeni_projekty pp
       on pp.id_zamestnance = z.id_zamestnance and pp.id_projektu = s.id_projektu
where z.id_zamestnance in (14, 18, 1, 11, 51, 63, 29, 42, 22, 77, 38, 5, 4, 34, 59)
  and l.akce = 'stazeni'
  and s.id_projektu = (select id_projektu from projekty where nazev = 'HELIOS')
  and pp.id_zamestnance is null
order by z.id_zamestnance asc;

--10 ukol
select z.id_zamestnance, z.jmeno, z.prijmeni,
       c.id_karty, c.kod_karty, c.uroven_opravneni, c.stav
from zamestnanci z
full outer join cipove_karty c on z.id_zamestnance = c.id_zamestnance
where c.id_karty is null or z.id_zamestnance is null
order by c.id_karty asc, z.id_zamestnance asc;

--11 ukol
select m.id_mistnosti, m.nazev, m.min_uroven,
       min(pb.cas_pristupu) as prvni_cas,
       max(pb.cas_pristupu) as posledni_cas
from pristupy_budova pb
inner join cipove_karty c on pb.id_karty = c.id_karty
inner join mistnosti m on pb.id_mistnosti = m.id_mistnosti
where c.id_zamestnance is null
  and c.stav = 'aktivni'
  and pb.povoleno = 1
  and pb.cas_pristupu between '2026-05-14 00:00:00' and '2026-05-14 23:59:59'
group by m.id_mistnosti, m.nazev, m.min_uroven
order by prvni_cas asc, m.id_mistnosti asc;