
------------------------------------------------------------------------------
--Autor: Micha Porako
--Tytu projektu: Automat MPK
--Termin zaj: Pitek 17;45
--Data: 16.01
------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;

package Stan_Automatu is

	type stan is (
        Start,
        Wybieranie_Biletu,
        Podsumowanie_kwoty,
        Pobieranie_kwoty,
        Zapis_do_Linii,
        Zapis_linii_do_Pliku,
        Drukowanie_Biletu
    );

end Stan_Automatu;

package body Stan_Automatu is
 
end Stan_Automatu;