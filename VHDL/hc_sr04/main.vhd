LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.numeric_std.ALL;
use work.constants_types.all;

ENTITY main IS
    PORT (
       
        Clock100MHz : IN  std_logic;
        reset: in std_logic;  
       
        RS, E   : OUT std_logic;
        lcd_data    : OUT std_logic_vector(3 downto 0);
         
        Echo: in std_logic;  
        Trig: out std_logic;
        
        Trig_extra: out std_logic;
            Echo_previous_extra: out std_logic;
            Echo_current_extra:  out std_logic;
            
            start_extra      : out  std_logic;
       
       distance_result: out std_logic_vector(9 downto 0);
       
        Segment_A, Segment_B, Segment_C:  OUT std_logic
       
    );
END main;

ARCHITECTURE Behavioral OF main IS    
   
    COMPONENT lcd_controller
        PORT (
                Clock100MHz : IN  std_logic;
                reset: in std_logic;  
               
                RS, E   : OUT std_logic;
                lcd_data    : OUT std_logic_vector(3 downto 0);
               
                distance_to_display: in STD_LOGIC_VECTOR (9 DOWNTO 0)
                

        );
    END COMPONENT;

   
    COMPONENT distance IS
        PORT (
                Clock100MHz : IN  std_logic;
                reset: in std_logic;
               
                start      : in  std_logic;
                done       : out std_logic;
                
                start_extra      : out  std_logic;
                 
                Echo_unstable: in std_logic;  
                Trig: out std_logic;
                
                Trig_extra: out std_logic;
                Echo_previous_extra: out std_logic;
                Echo_current_extra:  out std_logic;
               
                distance_result: out std_logic_vector(9 downto 0);
                
                Segment_A, Segment_B, Segment_C:  OUT std_logic
        );
    END COMPONENT;

   
    SIGNAL start_internal : STD_LOGIC := '0';
    signal distance_result_internal: std_logic_vector(9 downto 0):= (others => '0');
    signal done_internal: STD_LOGIC := '0';
    signal distance_last_value : std_logic_vector(9 downto 0) := (others => '0');
         
    signal tick_cnt       : integer range 0 to START_MEASUREMENT := 0;
   
    SIGNAL lcd_clk_cnt : INTEGER RANGE 0 TO 200_000_000 := 0;
    SIGNAL counter : INTEGER RANGE 0 TO 10_000_002 := 0;
    SIGNAL counter_limit : INTEGER := 10_000_000;    
 
    SIGNAL lcd_reset : STD_LOGIC := '0';
    signal distance_reset : STD_LOGIC := '0';

BEGIN

    u_distance : distance
    port map (
      Clock100MHz     => Clock100MHz,
      reset           => lcd_reset,
      start           => start_internal,
      done            => done_internal,
      start_extra => start_internal,
      Echo_unstable   => Echo,
      Trig            => Trig,
      Trig_extra => Trig_extra,
      Echo_previous_extra => Echo_previous_extra, 
      Echo_current_extra => Echo_current_extra,
      distance_result => distance_result_internal,
      Segment_A => Segment_A,
      Segment_B => Segment_B,
      Segment_C => Segment_C
    );
   
    u_lcd : lcd_controller
    port map (
      Clock100MHz => Clock100MHz,
      reset       => reset,
      RS          => RS,
      E           => E,
      lcd_data    => lcd_data,
      distance_to_display => distance_last_value
    );
   
   
    process(Clock100MHz)
        begin
            if rising_edge(Clock100MHz) then
              if reset = '0' then

                tick_cnt   <= 0;
                start_internal <= '0';
              else
                if tick_cnt < START_MEASUREMENT-1 then
                  tick_cnt   <= tick_cnt + 1;
                  start_internal <= '0';
                else
                  tick_cnt   <= 0;
                  start_internal <= '1';   -- one-cycle trigger for distance FSM
                end if;
              end if;
            end if;
        end process;
   
    process(Clock100MHz)
        begin
            if rising_edge(Clock100MHz) then
                if done_internal = '1' then
                    distance_last_value <= distance_result_internal;
                end if;
            end if;
        end process;



    process (Clock100MHz)
    BEGIN
        IF rising_edge(Clock100MHz) THEN
            lcd_clk_cnt <= lcd_clk_cnt + 1;
           
            IF lcd_clk_cnt > RESET_LCD THEN
                lcd_reset <= '0';        
                lcd_clk_cnt <= 0;        
            ELSE
                lcd_reset <= '1';        
            END IF;
        END IF;
    END process;

END Behavioral;