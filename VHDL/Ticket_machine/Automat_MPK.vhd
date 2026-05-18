------------------------------------------------------------------------------
--Autor: Micha Porako
--Tytu projektu: Automat MPK
--Termin zaj: Pitek 17;45
--Data: 16.01
------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.Bilety_Manager.all;
use work.Stan_Automatu.all;
use work.Zapis_Biletow.all;

-- Gwny modu Automatu biletowego, odpowiada za:
--   1) Przechodzenie przez stany (Start, Wybieranie_Biletu, Podsumowanie_kwoty, ...)
--   2) Obsug sygnaw wejciowych (dodaj, potwierdz_ilosc, wybrany_bilet, itp.)
--   3) Wyliczanie cznej kwoty biletw (sumuj_bilety)
--   4) Zapis do plikw za pomoc pakietu Zapis_Biletow (zapisz_do_linii, zapisz_do_pliku)
--   5) Kontrol czasu bezczynnoci (licznik_czasu)

entity Automat_MPK is
    Port(
        clk                : in  std_logic;          -- sygna zegarowy
        reset              : in  std_logic;          -- reset
        wybierz_bilet      : in  std_logic;          -- sygna, okreslajcy e uytkownik chce wybra biletu
        cancel             : in  std_logic;          -- anulowanie transakcji
        platnosc           : in  std_logic;          -- sygna okrelajcy platnosc
        wydrukowanie       : in  std_logic;          -- drukowanie biletu
        dodaj              : in  std_logic;          -- dodanie przez uytkownika bilety do "koszyka"
        potwierdz_ilosc    : in  std_logic;          -- przejcie do podsumowania kwoty
        wybrany_bilet      : in  bilet;              -- rodzaj wybranego biletu
        potwierdzenie_kwoty: in  std_logic;          -- zatwierdzenie obliczonej kwoty

        calkowita_kwota_out : out std_logic_vector(7 downto 0); -- Warto cznej kwoty
        stan_obecny_out      : out stan                        -- stan obecny automatu, gwnie dodany w celu kontroli w testbenchu
    );
end Automat_MPK;

architecture Behavioral of Automat_MPK is
    -- Signal Declarations
    signal stan_obecny   : stan := Start; -- aktualny stan automatu
    signal stan_nastepny : stan;    -- nastpny stan automatu 
    signal licznik_czasu : std_logic_vector(5 downto 0) := (others => '0');
         -- Licznik czasu bezczynnoci, jeli przekroczony, automat powraca do stanu Start

    signal calkowita_kwota : std_logic_vector(7 downto 0) := (others => '0');
         -- Rejestr przechowujcy sum kosztu biletw

    signal ilosc_biletow : bilety_pasazera := (others => 0);
         -- Tablica, w ktrej przechowywane s bilety uytkownika

    -- Sygnay sterujce zapisem do pliku 
    signal status_do_linii : std_logic := '0';
    signal status_do_pliku : std_logic := '0';

    -- staa okrelajca maksymalny czas bezczynnoci
    constant maksymalny_czas : unsigned(5 downto 0) := to_unsigned(20, 6);
	 
	 
	
begin

    -------------------------------------------------------------------------
    -- w tym procesie obugiwane jest przechodzenie automatu do
	 -- rnych stanw w zalenoci od sygnaw wejciowych
    -------------------------------------------------------------------------
    obsluga_stanow : process(
        stan_obecny,
        cancel,
        platnosc,
        wybrany_bilet,
        wybierz_bilet,
        potwierdzenie_kwoty,
        dodaj,
        potwierdz_ilosc,
        wydrukowanie
    )
    begin
        case stan_obecny is
            when Start =>
				
                if cancel = '1' then
                    stan_nastepny <= Start;
                elsif wybierz_bilet = '1' then
                    stan_nastepny <= Wybieranie_Biletu;
                else
                    stan_nastepny <= Start;
                end if;

            when Wybieranie_Biletu =>
                if cancel = '1' then
                    stan_nastepny <= Start;
                elsif dodaj = '1' then
                    stan_nastepny <= Wybieranie_Biletu;
                elsif potwierdz_ilosc = '1' then
                    stan_nastepny <= Podsumowanie_kwoty;
                else
                    stan_nastepny <= Wybieranie_Biletu;
                end if;

            when Podsumowanie_kwoty =>
                if cancel = '1' then
                    stan_nastepny <= Start;
                elsif potwierdzenie_kwoty = '1' then
                    stan_nastepny <= Pobieranie_kwoty;
                else
                    stan_nastepny <= Podsumowanie_kwoty;
                end if;

            when Pobieranie_kwoty =>
                if cancel = '1' then
                    stan_nastepny <= Start;
                elsif platnosc = '1' then
                    stan_nastepny <= Zapis_do_Linii;
                else
                    stan_nastepny <= Pobieranie_kwoty;
                end if;

            when Zapis_do_Linii =>
                stan_nastepny <= Zapis_linii_do_Pliku;

            when Zapis_linii_do_Pliku =>
                stan_nastepny <= Drukowanie_Biletu;

            when Drukowanie_Biletu =>
                if wydrukowanie = '1' then
                    stan_nastepny <= Start;
                else
                    stan_nastepny <= Drukowanie_Biletu;
                end if;

            when others =>
                stan_nastepny <= Start;
        end case;
    end process obsluga_stanow;

    -------------------------------------------------------------------------
    -- w tym procesie z kolei obugiwane s funkcjonalnoci ktre automat
	 -- musi wykona bdc w konkretnym stanie
    -------------------------------------------------------------------------
    zegar : process(clk, reset)
        variable s : integer;
    begin
        if reset = '1' then
            stan_obecny <= Start;
            ilosc_biletow <= (others => 0);
            calkowita_kwota <= (others => '0');
            licznik_czasu <= (others => '0');
        elsif rising_edge(clk) then
            stan_obecny <= stan_nastepny;

            case stan_obecny is
                when Start =>
                    ilosc_biletow <= (others => 0);
                    calkowita_kwota <= (others => '0');

                when Wybieranie_Biletu =>
                    if dodaj = '1' then
                        ilosc_biletow(wybrany_bilet) <= ilosc_biletow(wybrany_bilet) + 1;
                    end if;

                when Podsumowanie_kwoty =>
                    s := sumuj_bilety(ilosc_biletow);
                    calkowita_kwota <= std_logic_vector(to_unsigned(s, 8));
						  
					when Zapis_do_Linii =>
                    zapisz_do_linii(ilosc_biletow, calkowita_kwota);

                when Zapis_linii_do_Pliku =>
                    zapisz_do_pliku(ilosc_biletow, calkowita_kwota);

                when Drukowanie_Biletu =>
                    if wydrukowanie = '1' then
						  -- naley zresetowa ilo biletw po wydrukowaniu
                        ilosc_biletow <= (others => 0);
                    end if;	  

                when others =>
                    ilosc_biletow <= ilosc_biletow;
                    calkowita_kwota <= calkowita_kwota;
            end case;

            -- Licznik czasu logic
            if (stan_obecny = Wybieranie_Biletu or 
                stan_obecny = Podsumowanie_kwoty or
                stan_obecny = Pobieranie_kwoty) then

					-- gdy uytkownik wykae jakkolwiek dzialanie wtedy licznik resetowany jest do 0
                if (wybierz_bilet = '1' or
                    cancel = '1' or
                    dodaj = '1' or
                    potwierdz_ilosc = '1' or
                    potwierdzenie_kwoty = '1' or
                    platnosc = '1') then
                    licznik_czasu <= (others => '0');
                else
                    licznik_czasu <= std_logic_vector(unsigned(licznik_czasu) + 1);
                    if unsigned(licznik_czasu) >= unsigned(maksymalny_czas) then
                        stan_obecny <= Start;
                    end if;
                end if;
            else
                licznik_czasu <= (others => '0');
            end if;
        end if;
    end process zegar;

    -------------------------------------------------------------------------
    -- przypisujemy sygnay wew do sygnaw wyjciowych dziki temu mona je 
	 -- podglda w testbenchu
    -------------------------------------------------------------------------
    calkowita_kwota_out <= calkowita_kwota;
    stan_obecny_out <= stan_obecny;

end Behavioral;