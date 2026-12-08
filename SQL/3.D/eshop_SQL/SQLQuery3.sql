create or alter view v_produkty_kategorie as
select
	p.id_produkt,
	p.nazev nazev_produktu,
	k.nazev katgorie,
	p.cena,
	p.skladem
from Produkty p join Kategorie k on
	p.id_kategorie = k.id_kategorie
go
select * from v_produkty_kategorie where cena > 10000 order by cena desc