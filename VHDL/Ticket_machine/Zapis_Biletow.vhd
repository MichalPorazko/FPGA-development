------------------------------------------------------------------------------
--Autor: Micha Porako
--Tytu projektu: Automat MPK
--Termin zaj: Pitek 17;45
--Data: 16.01
------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use STD.TEXTIO.all;
-- Podajemy odnonik do pliku z ktrych potrzebne sa konkretne funkcjonalnoci
use work.Bilety_Manager.all;

-------------------------------------------------------------------------------
-- PAKIET ZAPIS_BILETOW
--  W tym pakiecie znajduj si procedury i funkcje obsugujce zapis do pliku,
--  funkcje w tym pliku buduj string z informacjami o wybranych biletach
--  oraz kwocie kocowej, a nastpnie zostaje to zapisane do pliku.
-------------------------------------------------------------------------------
package Zapis_Biletow is

  ----------------------------------------------------------------------------
  -- Procedura, ktra wstawia znak nowej linii (LF) do acucha s
  -- i inkrementuje indeks (idx)
  ----------------------------------------------------------------------------
  procedure nowa_linia(
    variable s    : inout string;
    variable idx  : inout integer
  );

  ----------------------------------------------------------------------------
  -- Procedura, ktra wstawia nagwek "Lista biletow:" i przechodzi do nowej linii.
  ----------------------------------------------------------------------------
  procedure zapis_naglowka(
    variable s    : inout string;
    variable idx  : inout integer
  );

  ----------------------------------------------------------------------------
  -- Funkcja, ktra zwraca nazw biletu string na podstawie jego typu.
  ----------------------------------------------------------------------------
  function bilet_name(b: bilet) return string;

  ----------------------------------------------------------------------------
  -- Procedura, ktra dopisuje do string bilety dla kadego rodzzaju biletu, 
  -- dla tych biletw ktrych ilo jest wiksza od 0
  ----------------------------------------------------------------------------
  procedure bilety_to_string(
    bilety  : in bilety_pasazera;
    variable s    : inout string;
    variable idx  : inout integer
  );

  ----------------------------------------------------------------------------
  -- Procedura dopisujca do string kwote kocow biletw
  ----------------------------------------------------------------------------
  procedure calkowita_kwota_to_string(
    variable s     : inout string;
    variable idx   : inout integer;
    calkowita_kwota: in std_logic_vector(7 downto 0)
  );

  ----------------------------------------------------------------------------
  -- Procedura pomocnicza, wykonuje wszystkie 3 wymienione wyej funkcje
  ----------------------------------------------------------------------------
  procedure buduj_lancuch(
    bilety         : in bilety_pasazera;
    calkowita_kwota: in std_logic_vector(7 downto 0);
    variable s     : inout string;
    variable idx   : inout integer
  );
  procedure zapisz_do_linii(
    bilety         : in bilety_pasazera;
    calkowita_kwota: in std_logic_vector(7 downto 0)
  );
  procedure zapisz_do_pliku(
    bilety         : in bilety_pasazera; 
    calkowita_kwota: in std_logic_vector(7 downto 0)
  );

end Zapis_Biletow;

package body Zapis_Biletow is

  ----------------------------------------------------------------------------
  -- Wstawiamy znak nowej linii (LF) do acucha s w pozycji idx
  -- i zwikszamy idx o 1.
  ----------------------------------------------------------------------------
  procedure nowa_linia(
    variable s   : inout string;
    variable idx : inout integer
  ) is
  begin
    s(idx) := LF;  -- LF z pakietu std.textio (ASCII 10)
	 -- idx pozwala rcznie okrela, w ktrym miejscu w tym acuchu zaczynamy wstawia kolejne znaki
    idx := idx + 1;
  end procedure;


  procedure zapis_naglowka(
    variable s   : inout string;
    variable idx : inout integer
  ) is
  begin
    -- Kopiujemy 13 znakw "Lista biletow:"
    s(idx to idx + 12) := "Lista biletow:";
    idx := idx + 13;
    -- Dodajemy znak nowej linii
    nowa_linia(s, idx);
  end procedure;


  function bilet_name(b: bilet) return string is
  begin
    case b is
      when Ulgowy_jednorazowy   => return "Ulgowy jednorazowy";
      when Ulgowy_czas_15       => return "Ulgowy czasowy na 15 minut";
      when Ulgowy_czas_60       => return "Ulgowy czasowy na 60 minut";
      when Normal_jednorazowy   => return "Normalny jednorazowy";
      when Normal_czas_15       => return "Normalny czasowy na 15 minut";
      when Normal_czas_60       => return "Normalny czasowy na 60 minut";
      when others               => return "Nieznany bilet";
    end case;
  end function;

  procedure bilety_to_string(
    bilety  : in bilety_pasazera;
    variable s   : inout string;
    variable idx : inout integer
  ) is
    variable nazwa_biletu  : string(1 to 32);
    variable sztuki_biletu : string(1 to 11);
    variable len_nazwa     : integer;
    variable len_sztuki    : integer;
  begin
    -- Iterujemy po tablicy bilety z biletami pasaera
    for b in bilety'range loop
      -- Jeli liczba biletw danego typu > 0, wypisujemy go
      if bilety(b) > 0 then
        nazwa_biletu  := bilet_name(b);
        len_nazwa     := nazwa_biletu'length;
        sztuki_biletu := integer'image(bilety(b));
        len_sztuki    := sztuki_biletu'length;

        -- Skopiowanie nazwy biletu
        s(idx to idx + len_nazwa - 1) := nazwa_biletu;
        idx := idx + len_nazwa;

        -- Wstawienie dwukropka i spacji
        s(idx) := ':';
        idx := idx + 1;
        s(idx) := ' ';
        idx := idx + 1;

        -- Skopiowanie liczby biletw (np. " 3" lub " 10")
        s(idx to idx + len_sztuki - 1) := sztuki_biletu;
        idx := idx + len_sztuki;

        -- Nowa linia po kadej pozycji
        nowa_linia(s, idx);
      end if;
    end loop;
  end procedure;


  procedure calkowita_kwota_to_string(
    variable s     : inout string;
    variable idx   : inout integer;
    calkowita_kwota: in std_logic_vector(7 downto 0)
  ) is
    variable total_str : string(1 to 11);
    variable kwota_int : integer := to_integer(unsigned(calkowita_kwota));
    variable len_total : integer;
  begin
    -- konwersja kwota_int -> acuch (np. " 15")
    total_str := integer'image(kwota_int);
    len_total := total_str'length;

    -- Kopiujemy "Kwota koncowa: "
    s(idx to idx + 15) := "Kwota koncowa: ";
    idx := idx + 16;

    -- Kopiujemy tekst liczby z total_str
    s(idx to idx + len_total - 1) := total_str;
    idx := idx + len_total;

    -- Nowa linia
    nowa_linia(s, idx);
  end procedure;

  procedure buduj_lancuch(
    bilety         : in bilety_pasazera;
    calkowita_kwota: in std_logic_vector(7 downto 0);
    variable s     : inout string;
    variable idx   : inout integer
  ) is
  begin
    zapis_naglowka(s, idx);
    bilety_to_string(bilety, s, idx);
    calkowita_kwota_to_string(s, idx, calkowita_kwota);
  end procedure;

  procedure zapisz_do_linii(
    bilety         : in bilety_pasazera;
    calkowita_kwota: in std_logic_vector(7 downto 0)
  ) is
    variable s   : string(1 to 200) := (others => ' ');
    variable idx : integer := 1;
    file output_file : text open write_mode is "tymczasowy_zapis.txt";
    variable lin : line;
  begin
    buduj_lancuch(bilety, calkowita_kwota, s, idx);

    -- Zapis do zmiennej typu line
    write(lin, s);
    -- Wypisanie caej linii do pliku output_file
    writeline(output_file, lin);

  end procedure;


  procedure zapisz_do_pliku(
    bilety         : in bilety_pasazera; 
    calkowita_kwota: in std_logic_vector(7 downto 0)
  ) is
    variable s   : string(1 to 200) := (others => ' ');
    variable idx : integer := 1;
    file output_file : text open write_mode is "Bilet.TXT";
    variable lin : line;
  begin
    buduj_lancuch(bilety, calkowita_kwota, s, idx);

    -- Zapis do linii
    write(lin, s);
    writeline(output_file, lin);

  end procedure;

end Zapis_Biletow;