------------------------------------------------------------------------------
--Autor: Micha Porako
--Tytu projektu: Automat MPK
--Termin zaj: Pitek 17;45
--Data: 16.01
------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;


-- Pakiet Bilety_Manager odpowiada za logik samych biletw czyli ich ceny, 
-- ilo wybran przez uytkownika , sum biletw ybranych przez uytkownika
package Bilety_Manager is


	type bilet is (
        Ulgowy_jednorazowy,
        Ulgowy_czas_15,
        Ulgowy_czas_60,
        Normal_jednorazowy,
        Normal_czas_15,
        Normal_czas_60
    );
   
	----------------------------------------------------------------------------
    -- Tablica 'bilety_pasazera' przechowuje bilety wybrane przez pasaera,
    -- indeks tablicy to rodzaj biletu, a warto - ile sztuk uytkownik wybra
    ----------------------------------------------------------------------------
   type bilety_pasazera is array(bilet) of integer range 0 to 255;
	
	--ceny biletw
	constant cena_ulgowy_jednorazowy : integer := 2; 
	constant cena_ulgowy_15         : integer := 3;
	constant cena_ulgowy_60         : integer := 5;
	constant cena_normal_jednorazowy: integer := 4;
	constant cena_normal_15         : integer := 6;
	constant cena_normal_60         : integer := 10;

	function sumuj_bilety(bilety : bilety_pasazera) return integer;


end Bilety_Manager;


package body Bilety_Manager is

	function sumuj_bilety(bilety : bilety_pasazera) return integer is
		variable s : integer := 0;
		begin
		 s := s + bilety(Ulgowy_jednorazowy)  * cena_ulgowy_jednorazowy;
		 s := s + bilety(Ulgowy_czas_15)   * cena_ulgowy_15;
		 s := s + bilety(Ulgowy_czas_60)   * cena_ulgowy_60;
		 s := s + bilety(Normal_jednorazowy) * cena_normal_jednorazowy;
		 s := s + bilety(Normal_czas_15)  * cena_normal_15;
		 s := s + bilety(Normal_czas_60)  * cena_normal_60;
		 return s;
	end function;

 
end Bilety_Manager;