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

entity test is
end entity test;

architecture tb of test is

    component Automat_MPK is
        port(
            clk                  : in  std_logic;
            reset                : in  std_logic;
            wybierz_bilet        : in  std_logic;
            cancel               : in  std_logic;
            platnosc             : in  std_logic;
            wydrukowanie         : in  std_logic;

            -- Nowe porty do sterowania
            dodaj                : in  std_logic;
            potwierdz_ilosc      : in  std_logic;
            wybrany_bilet        : in  bilet;
            potwierdzenie_kwoty  : in  std_logic;

            -- Wyjcia
            calkowita_kwota_out  : out std_logic_vector(7 downto 0);
            stan_obecny_out      : out stan
        );
    end component;

    --------------------------------------------------------------------------
    -- Parametry i sygnay
    --------------------------------------------------------------------------
    constant clk_period : time := 10 ns;

    -- Sygnay sterujce zegarem i resetem
    signal clk                  : std_logic := '0';
    signal reset                : std_logic := '0';

    -- Sygnay wejciowe do Automat_MPK
    signal wybierz_bilet        : std_logic := '0';
    signal cancel               : std_logic := '0';
    signal platnosc             : std_logic := '0';
    signal wydrukowanie         : std_logic := '0';
    signal dodaj                : std_logic := '0';
    signal potwierdz_ilosc      : std_logic := '0';
    signal wybrany_bilet        : bilet;
    signal potwierdzenie_kwoty  : std_logic := '0';

    -- Sygnay wyjciowe z Automat_MPK
    signal calkowita_kwota_out  : std_logic_vector(7 downto 0);
    signal stan_obecny_tb       : stan;   -- do podgldu stanu

begin

    uut: Automat_MPK
        port map(
            clk                 => clk,
            reset               => reset,
            wybierz_bilet       => wybierz_bilet,
            cancel              => cancel,
            platnosc            => platnosc,
            wydrukowanie        => wydrukowanie,
            dodaj               => dodaj,
            potwierdz_ilosc     => potwierdz_ilosc,
            wybrany_bilet       => wybrany_bilet,
            potwierdzenie_kwoty => potwierdzenie_kwoty,
            calkowita_kwota_out => calkowita_kwota_out,
            stan_obecny_out     => stan_obecny_tb
        );

    --------------------------------------------------------------------------
    -- Generacja zegara (clock)
    --------------------------------------------------------------------------
    clk_gen : process
    begin
        while true loop
            clk <= '0';
            wait for clk_period/2;
            clk <= '1';
            wait for clk_period/2;
        end loop;
    end process clk_gen;

    test_process : process
    begin
   ----------------------------------------------------------------------
		  -- Uytkownik wybiera:
        --    jeden Normal_jednorazowy i jeden Ulgowy_czas_15,
        --    przechodzi do Podsumowanie_kwoty, 
		  --    wlcza sie przycisk reset
		  -- 		powrot do stanu Start
		  --     powtarzamy cay proces dla przycisku cancel
        ----------------------------------------------------------------------
			
			wait for clk_period*5;
			
        -- przechodzimy do stanu Wybieranie_Biletu
        wybierz_bilet <= '1';
        wait for clk_period;
        wybierz_bilet <= '0';
        wait for clk_period*2;

        -- wybor Normal_jednorazowy
        wybrany_bilet <= Normal_jednorazowy;
        wait for clk_period;
        dodaj <= '1';
        wait for clk_period;
        dodaj <= '0';
        wait for clk_period*2;

        -- wybor Ulgowy_czas_15
        wybrany_bilet <= Ulgowy_czas_15;
        wait for clk_period;
        dodaj <= '1';
        wait for clk_period;
        dodaj <= '0';
        wait for clk_period*2;

        -- przechodzimy do Podsumowanie_kwoty (potwierdz_ilosc)
        potwierdz_ilosc <= '1';
        wait for clk_period;
        potwierdz_ilosc <= '0';
        wait for clk_period*2;

        -- wlaczamy reset
        reset <= '1';
        wait for clk_period;
        reset <= '0';
        wait for clk_period*2;
		  
		  wybierz_bilet <= '1';
        wait for clk_period;
        wybierz_bilet <= '0';
        wait for clk_period*2;

        -- wyobr Normal_jednorazowy
        wybrany_bilet <= Normal_jednorazowy;
        wait for clk_period;
        dodaj <= '1';
        wait for clk_period;
        dodaj <= '0';
        wait for clk_period*2;

        -- wybor Ulgowy_czas_15
        wybrany_bilet <= Ulgowy_czas_15;
        wait for clk_period;
        dodaj <= '1';
        wait for clk_period;
        dodaj <= '0';
        wait for clk_period*2;

        -- przechodzimy do Podsumowanie_kwoty (potwierdz_ilosc)
        potwierdz_ilosc <= '1';
        wait for clk_period;
        potwierdz_ilosc <= '0';
        wait for clk_period*2;

        -- wlaczamy reset
        cancel <= '1';
        wait for clk_period;
        cancel <= '0';
        wait for clk_period*2;
		  
		  

        -- sprawdzamy czy powrocil do stanu Start
        assert (stan_obecny_tb = Start)
            report "Scenario 2 Failed: Nie ma powrotu do stanu Start!"
            severity error;
				
		--------------------------------------------------------------------------------
		-- Uzytkownik wybiera:
			-- 2 bilety normalne na 60 minut
			-- 4 bilety ulgowye jednorazowe
			-- 4 bilety normalne jednorazowe
		--------------------------------------------------------------------------------
		report "Scenario 4: Timeout test in Pobieranie_kwoty state.";

		-- przejcie ze Start do Wybieranie_Biletu
		wybierz_bilet <= '1';
		wait for clk_period;
		wybierz_bilet <= '0';
		wait for clk_period*2;

		-- dodajemy 2 bilety normalne na 60 minut
		wybrany_bilet <= Normal_czas_60;
		for i in 1 to 2 loop
			 dodaj <= '1';
			 wait for clk_period;
			 dodaj <= '0';
			 wait for clk_period;
		end loop;

		-- dodajemy  4 bilety ulgowe jednorazowe
		wybrany_bilet <= Ulgowy_jednorazowy;
		for i in 1 to 4 loop
			 dodaj <= '1';
			 wait for clk_period;
			 dodaj <= '0';
			 wait for clk_period;
		end loop;

		-- dodajemy 4 bilety normalne jednorazowe
		wybrany_bilet <= Normal_jednorazowy;
		for i in 1 to 4 loop
			 dodaj <= '1';
			 wait for clk_period;
			 dodaj <= '0';
			 wait for clk_period;
		end loop;

		-- przechodzimy do Podsumowanie_kwoty
		potwierdz_ilosc <= '1';
		wait for clk_period;
		potwierdz_ilosc <= '0';
		wait for clk_period*2;

		-- potwierdzamy kwote za bilety
		potwierdzenie_kwoty <= '1';
		wait for clk_period;
		potwierdzenie_kwoty <= '0';
		wait for clk_period*2;

		-- teraz automat znajduje si w stanie Pobieranie_kwoty,  i czeka na dzialanie
		-- czekamy 200 ms czyli tyle ile wynosi tala maksymalny_czas w Automat_MPK
		
		wait for clk_period * 20; 
		
        ----------------------------------------------------------------------
        -- Uytkownik wybiera jeden bilet Ulgowy jednorazowy
        ----------------------------------------------------------------------

        -- Wybr biletu
        wybierz_bilet <= '1';
        wait for clk_period;
        wybierz_bilet <= '0';
        wait for clk_period*2;

        wybrany_bilet <= Ulgowy_jednorazowy;
        wait for clk_period;
        dodaj <= '1';
        wait for clk_period;
        dodaj <= '0';
        wait for clk_period*2;

        -- Potwierdzamy ilo, przejcie do Podsumowanie_kwoty
        potwierdz_ilosc <= '1';
        wait for clk_period;
        potwierdz_ilosc <= '0';
        wait for clk_period*2;

        --  Potwierdzamy kwot (przechodzimy do Pobieranie_kwoty)
        potwierdzenie_kwoty <= '1';
        wait for clk_period;
        potwierdzenie_kwoty <= '0';
        wait for clk_period*2;

        -- Patno (platnosc='1') -> przejcie do Zapis_do_Linii
        platnosc <= '1';
        wait for clk_period;
        platnosc <= '0';
        wait for clk_period*2;

        wait for clk_period*4;

        -- w stanie Drukowanie_Biletu -> nacinicie 'wydrukowanie'
        wydrukowanie <= '1';
        wait for clk_period;
        wydrukowanie <= '0';
        wait for clk_period*2;

        --  Automat powinien wrci do Start
        assert (stan_obecny_tb = Start)
            report "Scenario 3 Failed: Automat nie powrci do stanu Start"
            severity error;

        report "All test scenarios completed successfully.";
		  
			wait for clk_period*2;


        wait;
    end process test_process;

end architecture tb;