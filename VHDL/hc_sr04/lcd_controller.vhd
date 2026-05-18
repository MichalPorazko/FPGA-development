LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
use IEEE.std_logic_unsigned.all;
use work.constants_types.all;


ENTITY lcd_controller IS
   PORT(
      Clock100MHz : IN  std_logic;
      reset: in std_logic;  

      RS, E   : OUT std_logic;
      lcd_data    : OUT std_logic_vector(3 downto 0);
     
      distance_to_display: in STD_LOGIC_VECTOR (9 DOWNTO 0)

     
               
   );
END lcd_controller;


ARCHITECTURE rtl OF lcd_controller IS
   
  signal counter     : std_logic_vector (3 downto 0) := (others => '0');

  signal data_buffer  :  std_logic_vector(7 downto 0);
   
  signal state, next_command         : state_t;
   
  signal clk_count_400hz             : integer range 0 to 250000 := 0;
  signal Clock400Hz            : std_logic;
 
  SIGNAL char_index : unsigned(5 DOWNTO 0) := (OTHERS => '0');
  signal current_line : std_logic := '0';
   
  SIGNAL char_to_display : STD_LOGIC_VECTOR (7 DOWNTO 0)    := (OTHERS => '0');
  signal char          : STD_LOGIC_VECTOR (7 DOWNTO 0)           := (OTHERS => '0');
   
  SIGNAL ready : boolean := true;
 
  signal hundreds, tens, oneness : natural range 0 to 9;
  signal ascii_hundreds, ascii_tens, ascii_oneness : std_logic_vector(7 downto 0);  
 
 
 

 
BEGIN



    process(Clock100MHz)
    begin
        if rising_edge(Clock100MHz) then
            if reset = '0' then
                clk_count_400hz <= 0;
                Clock400Hz <= '0';
            else
                if clk_count_400hz = 250000 then
                    clk_count_400hz <= 0;
                    Clock400Hz <= not Clock400Hz;
                else
                    clk_count_400hz <= clk_count_400hz + 1;
                end if;
            end if;
        end if;
    end process;


 
    process (Clock400Hz, reset)
    begin
            if reset = '0' then
               state <= power_up1;
               data_buffer <= "00110000"; -- RESET
               next_command <= power_up2;
               E <= '0';
               RS <= '0';
               char_index <= (OTHERS => '0');
               current_line <= '0';
               lcd_data <= (others => '0');
       
       
            elsif rising_edge(Clock400Hz) then
                     
                     case state is                      
                     
                           when power_up1 =>
                                RS <= '0';
                                data_buffer <= "00000011";
                                counter <= counter + 1;
                                if counter = "1001" then
                                    state <= SEND_LO;
                                    next_command <= power_up2;
                                end if;
                               
                               
                                 
                           when power_up2 =>
                                RS <= '0';
                                data_buffer <= "00000011";
                                counter <= counter + 1;
                                if counter = "1011" then
                                    state <= SEND_LO;
                                    next_command <= power_up3;
                                end if;
                               
                               
                               
                           when power_up3 =>
                                RS <= '0';
                                data_buffer <= "00000011";  
                                counter <= counter + 1;
                                if counter = "1100" then
                                    state <= SEND_LO;
                                    next_command <= power_up4;
                                end if;
                               
                               
                           when power_up4 =>
                                RS <= '0';
                                data_buffer <= "00000010";
                                next_command <= function_set;
                                state <= SEND_LO;   
                               
               
                           when function_set =>
                           
                                counter <= "0000";    --???          
                               
                                RS <= '0';
                                data_buffer <= "00101000";  
                                state <= send_hi;
                                next_command <= display_off;
                               
                               
                                 
                           when display_off =>
                                RS <= '0';
                                data_buffer <= "00001000";
                                state <= send_hi;
                                next_command <= display_clear;
                               
                               
                               
                           when display_clear =>
                                RS <= '0';
                                data_buffer <= "00000001";  
                                state <= send_hi;
                                next_command <= entry_mode_set;
                               
                               

                             
                             
                           when entry_mode_set =>
                                RS <= '0';
                                data_buffer <= "00000110";
                                state <= send_hi;
                                next_command <= display_on;
                                
                                
                          when display_on =>
                                RS <= '0';
                                data_buffer <= "00001100";
                                state <= send_hi;
                                next_command <= line1;
                                   
                               
                               
                               
                            when line1 =>
                                RS          <= '0';
                                data_buffer <= "10000000";      
                                state       <= send_hi;
                                next_command<= write_char;
                                current_line<= '0';
                               
                           
                           
                            when write_char =>
                                RS <= '1';
                                data_buffer <= char_to_display;    
                                char_index <= char_index + 1;    
                                state <= send_hi;
                               
                                if char_index = 15 and current_line = '0' then
                                    next_command <= line2;
                                   
                                elsif  char_index = 15 AND current_line = '1' then
                                    state <= HOLD;        
                                    next_command <= HOLD;
                                else
                                    next_command <= WRITE_CHAR;
                                end if;
                                                    
   
                       
                       
                       
                               
                            when line2 =>
                                RS          <= '0';
                                data_buffer <= "11000000";      -- 0xC0
                                state       <= send_hi;
                                next_command<= write_char;
                                current_line<= '1';
                                char_index <= (OTHERS => '0');
                           
                       
                       
                       
                           when SEND_HI =>
                                E <= '1';
                                lcd_data <= data_buffer(7 downto 4);
                                state <= WAIT_HI;
                               
                               
                            when WAIT_HI =>
                                E <= '0';
                                state <= SEND_LO;
                               
                               
                            when SEND_LO =>
                                E <= '1';
                                lcd_data <= data_buffer(3 downto 0);
                                state <= WAIT_LO;
                               
                               
                            when WAIT_LO =>
                                E <= '0';
                                state <= hold;
                               
                               
                            WHEN hold =>
                                if ready then
                                    --E <= '1';

                                    state <= next_command;
                                    ready <= false;
                                   
                                else
                                    ready <= true;
                                end if;
                           
                               
                            when others =>
                                state <= next_command;
              end case;    
                 
          end if;
         
    end process;
    
      process (Clock400Hz, reset, state, distance_to_display)
       
        variable distance_intermediate : natural;
        variable remainder: integer:= 0;
           
    BEGIN
        if reset = '0' then
            char <= "00100000";                    
        elsif rising_edge(Clock400Hz) then        
           
            if state = write_char then
               
                distance_intermediate := (to_integer(unsigned(distance_to_display)));
               
                hundreds <= distance_intermediate / 100;  
                remainder  := distance_intermediate - hundreds*100;
                tens <= remainder / 10;  
                oneness <= remainder - tens*10;
               
               
                CASE to_integer(char_index) IS
                        WHEN 0 => char <= digit_to_ascii(hundreds);
                        WHEN 1 => char <= digit_to_ascii(tens);
                        WHEN 2 => char <= digit_to_ascii(oneness);
                        WHEN 3 => char <= "00100000"; -- space
                        WHEN 5 => char <= "01000011"; -- C
                        WHEN 6 => char <= "01101101"; -- m
                        WHEN OTHERS => char <= "00100000"; -- space
                    END CASE;
                   
             end if;
             
                     
        end if;
       
    END PROCESS;
   
    char_to_display <= char;
   
   

END rtl;