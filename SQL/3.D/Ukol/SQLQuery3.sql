--uloha 1
select p.nazev as produkt, k.nazev as kategorie, p.cena from
Produkty p inner join Kategorie k on p.id_kategorie = k.id_kategorie order by k.nazev asc, p.cena desc

--uloha 2
select p.nazev, p.cena, p.skladem, d.nazev_firmy from
Produkty p inner join Dodavatele d on p.id_dodavatel = d.id_dodavatel where d.zeme = 'Èeská republika' and p.skladem > 0 order by p.cena desc

--uloha 3
select o.id_objednavka, o.datum_objednavky, o.celkova_cena, z.jmeno, z.prijmeni, z.mesto from
Objednavky o inner join Zakaznici z on o.id_zakaznik = z.id_zakaznik
where (z.mesto = 'Praha' or z.mesto = 'Brno') and o.stav = 'Dokonèená' order by o.celkova_cena desc

--uloha 4
select o.id_objednavka, d.nazev as dopravce, o.celkova_cena, d.cena_dopravy, o.celkova_cena + d.cena_dopravy as celkem_s_dopravou from
Objednavky o inner join Dopravci d on o.id_dopravce = d.id_dopravce
where d.doba_doruceni_dny = 1 and o.stav <> 'Stornována' order by celkem_s_dopravou desc

--uloha 11
select z.jmeno, z.prijmeni, z.mesto, o.id_objednavka, o.celkova_cena from
Zakaznici z left join Objednavky o on z.id_zakaznik = o.id_zakaznik order by z.prijmeni asc, o.id_objednavka asc

--uloha 12
select p.nazev, p.cena, p.skladem from
Produkty p left join Recenze r on p.id_produkt = r.id_produkt where r.id_recenze IS NULL order by p.cena desc

--uloha 14
select d.nazev, d.cena_dopravy, d.doba_doruceni_dny from
Objednavky o right join Dopravci d on o.id_dopravce = d.id_dopravce where o.id_objednavka IS NULL

--uloha 16
select p.nazev as produkt, p.cena, k.nazev as kategorie from
Produkty p full outer join Kategorie k on p.id_kategorie = k.id_kategorie order by k.nazev asc, p.nazev asc