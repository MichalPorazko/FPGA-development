library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;




package constants_types is


   constant CYCLES_40MS : std_logic_vector := "1001";  
   constant CYCLES_4_1MS: std_logic_vector := "0010";
   constant CYCLES_100US: std_logic_vector := "0001";
   
   
   TYPE masurement_state IS (IDLE, trigerring_impulse, MEASURE, FINISH); 
   
   
   TYPE state_t IS (power_up1, power_up2, power_up3, power_up4,
                    function_set, display_off, display_clear, display_on, entry_mode_set,
                    line1,   
                    write_char,     
                    line2,          
                    idle, 
                    send_hi, wait_hi, send_lo, wait_lo, hold);
                    
   
  constant TRIG_TICKS    : natural := integer(1000);
  constant MEASUREMENT_TIMEOUT_TICKS  : natural := integer(3_800_000);
  
  constant CALCULATE_TIMEOUT_TICKS  : natural := integer(3_800_000);
  
  constant START_MEASUREMENT: natural := integer(50_000_000);
  constant RESET_LCD: natural := integer(100_000_000);
   
   function digit_to_ascii(d : natural) return std_logic_vector;
   
   

end constants_types;

package body constants_types is   

   function digit_to_ascii(d : natural) return std_logic_vector is
    begin
      return "0011" & std_logic_vector(to_unsigned(d, 4));
    end function;     
 
end constants_types;