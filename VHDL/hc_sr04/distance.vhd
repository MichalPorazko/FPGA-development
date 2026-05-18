


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.constants_types.all;
use ieee.numeric_std.all;


entity distance is
       
       Port ( 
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
       
end distance;

architecture Behavioral of distance is
    
    signal state, next_state         : masurement_state := IDLE;
    
    
    signal trig_cnt    : natural range 0 to TRIG_TICKS := 0;
    signal measurement_timeout_cnt : natural range 0 to MEASUREMENT_TIMEOUT_TICKS := 0;
    
    signal calculation_timeout_cnt : natural range 0 to CALCULATE_TIMEOUT_TICKS := 0;
    
    signal width_cnt   : unsigned(31 downto 0) := (others => '0');
    
    
    
    signal trig_internal  : std_logic := '0';
    signal distance_result_internal : std_logic_vector(9 downto 0) := (others => '0');
    signal done_internal: std_logic := '0';
    
    
    signal echo_stable, echo_current : std_logic := '0';
    signal echo_previous          : std_logic := '0'; 
    
    constant number:  std_logic_vector:= "100001011111110"; 
    
    
    
    
    
    function rising(current, previous : std_logic) return boolean is
        begin
            return (current = '1' and previous = '0');
        end;
  
    function falling(current, previous : std_logic) return boolean is
        begin
            return (current = '0' and previous = '1');
        end;
        
        

    function calculate_distance(  cycles : unsigned) return std_logic_vector is
      
      constant K15 : unsigned(14 downto 0) := to_unsigned(17150, 15);
      constant frequency: unsigned(26 downto 0) := to_unsigned(100000000, 27);
      constant W   : natural := cycles'length + K15'length;
    
      variable cycles_ext : unsigned(cycles'length-1 downto 0);
      variable k_ext      : unsigned(K15'length-1 downto 0);
      variable frequency_unsigned: unsigned(frequency'length-1 downto 0);
      
      variable multiply_result       : unsigned(W-1 downto 0);   
      variable division_result       : unsigned(W-1 downto 0);  
      
      
    begin
    
      cycles_ext := (others => '0');
      cycles_ext(cycles'length-1 downto 0) := cycles;
    
      k_ext := (others => '0');
      k_ext(K15'length-1 downto 0) := K15;
    
      multiply_result := cycles_ext * k_ext;
      
      frequency_unsigned := (others => '0');
      frequency_unsigned(frequency'length-1 downto 0) := frequency;  
      division_result := (multiply_result / frequency);
       
      return std_logic_vector(division_result(9 downto 0));
      
    end function;

    

begin

    
    Trig     <= trig_internal;
    done <= done_internal;
    distance_result <= distance_result_internal;
    
    Trig_extra <= trig_internal; 
    Echo_previous_extra <= echo_previous;
    Echo_current_extra <= echo_current;
    
    start_extra <= start; 
    
    
    process(Clock100MHz)
        begin
            if rising_edge(Clock100MHz) then
                echo_stable   <= echo_unstable;
                echo_current   <= echo_stable;
                echo_previous <= echo_current;
            end if;
    end process;
    
    process(Clock100MHz)
    begin
        if rising_edge(Clock100MHz) then
            if reset = '0' then
            state          <= IDLE;
            trig_cnt    <= 0;
            measurement_timeout_cnt <= 0;
            width_cnt   <= (others => '0');
            trig_internal      <= '0';
            distance_result_internal     <= (others => '0');
            
        else
            
            state <= next_state;
            done_internal  <= '0'; 
            
            case state is
                
                when IDLE => 
                    trig_internal      <= '0';
                    trig_cnt    <= 0;
                    measurement_timeout_cnt <= 0;
                    width_cnt   <= (others => '0');
                    distance_result_internal     <= (others => '0');
                    
                    Segment_A <= '0';
                    Segment_B <= '0';
                    Segment_C <= '1';
                    
                    
                when trigerring_impulse =>
                    trig_internal <= '1';
                    if trig_cnt < TRIG_TICKS-1 then
                        trig_cnt <= trig_cnt + 1;
                    else
                        trig_internal   <= '0';
                        trig_cnt <= 0;
                    end if;    
                    
                    Segment_A <= '0';
                    Segment_B <= '1';
                    Segment_C <= '0';
                    
                
                when MEASURE =>
                    if measurement_timeout_cnt < MEASUREMENT_TIMEOUT_TICKS-1 then
                        measurement_timeout_cnt <= measurement_timeout_cnt + 1;
                    else
                        measurement_timeout_cnt <= 0;
                    end if;
                
                    if echo_current = '1' then
                        width_cnt <= width_cnt + 1;   -- count cycles while high
                    end if;
                    
                    Segment_A <= '1';
                    Segment_B <= '0';
                    Segment_C <= '0';
                
                when FINISH =>
                    if calculation_timeout_cnt < CALCULATE_TIMEOUT_TICKS-1 then
                        calculation_timeout_cnt <= calculation_timeout_cnt + 1;
                    else
                        calculation_timeout_cnt <= 0;
                    end if;
                    done_internal  <= '1';
                    distance_result_internal <= calculate_distance(width_cnt);
                    
                    Segment_A <= '1';
                    Segment_B <= '0';
                    Segment_C <= '1';
                    
                end case;
      end if;
    end if;
    end process;

    process(state, start, trig_cnt, echo_current, echo_previous, width_cnt, measurement_timeout_cnt)
      begin
      
        next_state <= state;
      
        case state is
          when IDLE =>
            if start = '1' then
              next_state <= trigerring_impulse;
            end if;
    
          when trigerring_impulse =>
            if trig_cnt = TRIG_TICKS-1 then
              next_state <= MEASURE;
            end if;
    
          when MEASURE =>
            if falling(echo_current, echo_previous) then
                
              next_state <= FINISH;
            elsif measurement_timeout_cnt = MEASUREMENT_TIMEOUT_TICKS-1 then
              next_state <= FINISH;  
            end if;  
    
          when FINISH =>
--            if start = '0' then
--              next_state <= IDLE;
--            end if;
            if calculation_timeout_cnt = CALCULATE_TIMEOUT_TICKS-1 then
                next_state <= FINISH;  
            end if;   
        end case;
      end process;


end architecture;
