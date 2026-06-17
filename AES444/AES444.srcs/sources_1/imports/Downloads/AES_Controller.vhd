----------------------------------------------------------------------------------------------------
-- Company				: ITI - Universität Stuttgart
-- Engineer				: Maël Gay
-- 
-- Create Date			: 04/04/2018 
-- Module Name			: AES_Controller
-- Target Device		: 
-- Description			: Top Module - Small Scale AES 444 - Controller
--
-- Version				: 1.0
-- Additional Comments	: 
----------------------------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--The IEEE.std_logic_unsigned contains definitions that allow 
--std_logic_vector types to be used with the + operator to instantiate a 
--counter.
use IEEE.std_logic_unsigned.all;

entity AES_Controller is
    Port ( BTN 			: in  STD_LOGIC_VECTOR (3 downto 0);
		   SW 			: in  STD_LOGIC_VECTOR (3 downto 0);
           CLK      	: in  STD_LOGIC;
           UART_TXD 	: out  STD_LOGIC
			  );
end AES_Controller;

architecture Behavioral of AES_Controller is

component UART_TX_CTRL
Port(
	SEND : in std_logic;
	DATA : in std_logic_vector(7 downto 0);
	CLK : in std_logic;          
	READY : out std_logic;
	UART_TX : out std_logic
	);
end component;

component Debouncer
Generic(
        DEBNC_CLOCKS : integer;
        PORT_WIDTH : integer);
Port(
		SIGNAL_I : in std_logic_vector(3 downto 0);
		CLK_I : in std_logic;          
		SIGNAL_O : out std_logic_vector(3 downto 0)
		);
end component;

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-------------------------------------------- MODIFY HERE -------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------

component AES
Port(
    plaintext : in std_logic_vector(63 downto 0);
    key : in std_logic_vector(63 downto 0);
    ciphertext : out std_logic_vector(63 downto 0)
		);
end component;

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------

component Array_to_Char
Port(
		array_in : in	std_logic_vector(63 downto 0);
		char_out : out	std_logic_vector(127 downto 0)
		);
end component;

component RNG64
Port(
		clk		: in	std_logic;
		rst		: in	std_logic;
		rnd		: out	std_logic_vector(63 downto 0)
		);
end component;

component RNG4
Port(
		clk		: in	std_logic;
		rst		: in	std_logic;
		rnd		: out	std_logic_vector(3 downto 0)
		);
end component;

--The type definition for the UART state machine type. Here is a description of what
--occurs during each state:
-- RST_REG     -- Do Nothing. This state is entered after configuration or a user reset.
--                The state is set to LD_INIT_STR.
-- LD_INIT_STR -- The Welcome String is loaded into the sendStr variable and the strIndex
--                variable is set to zero. The welcome string length is stored in the StrEnd
--                variable. The state is set to SEND_CHAR.
-- SEND_CHAR   -- uartSend is set high for a single clock cycle, signaling the character
--                data at sendStr(strIndex) to be registered by the UART_TX_CTRL at the next
--                cycle. Also, strIndex is incremented (behaves as if it were post 
--                incremented after reading the sendStr data). The state is set to RDY_LOW.
-- RDY_LOW     -- Do nothing. Wait for the READY signal from the UART_TX_CTRL to go low, 
--                indicating a send operation has begun. State is set to WAIT_RDY.
-- WAIT_RDY    -- Do nothing. Wait for the READY signal from the UART_TX_CTRL to go high, 
--                indicating a send operation has finished. If READY is high and strEnd = 
--                StrIndex then state is set to WAIT_BTN, else if READY is high and strEnd /=
--                StrIndex then state is set to SEND_CHAR.
-- WAIT_BTN    -- Do nothing. Wait for a button press on BTNU, BTNL, BTND, or BTNR. If a 
--                button press is detected, set the state to LD_BTN_STR.
-- LD_BTN_STR  -- The Button String is loaded into the sendStr variable and the strIndex
--                variable is set to zero. The button string length is stored in the StrEnd
--                variable. The state is set to SEND_CHAR.
type UART_STATE_TYPE is (RST_REG, LD_INIT_STR, RNG_INI, SEND_CHAR, RDY_LOW, WAIT_RDY, WAIT_BTN, LD_BTN0_STR, LD_BTN1_STR, LD_BTN2_STR, LD_BTN3_STR);

--The CHAR_ARRAY type is a variable length array of 8 bit std_logic_vectors. 
--Each std_logic_vector contains an ASCII value and represents a character in
--a string. The character at index 0 is meant to represent the first
--character of the string, the character at index 1 is meant to represent the
--second character of the string, and so on.
type CHAR_ARRAY is array (integer range<>) of std_logic_vector(7 downto 0);

constant RESET_CNTR_MAX : std_logic_vector(17 downto 0) := "110000110101000000";-- 100,000,000 * 0.002 = 200,000 = clk cycles per 2 ms

constant MAX_STR_LEN : integer := 64;

constant WELCOME_STR_LEN : natural := 29;
constant BTN0_STR_LEN : natural := 41;
constant BTN1_STR_LEN : natural := 40;
constant BTN2_STR_LEN : natural := 13;
constant BTN3_STR_LEN : natural := 34;

--Welcome string definition. Note that the values stored at each index
--are the ASCII values of the indicated character.
constant WELCOME_STR : CHAR_ARRAY(0 to 28) := (		X"48",  --H
													X"61",  --a
													X"72",  --r
													X"64",  --d
													X"77",  --w
													X"61",  --a
													X"72",  --r
													X"65",  --e
													X"2D",  ---
													X"4F",  --O
													X"72",  --r
													X"69",  --i
													X"65",  --e
													X"6E",  --n
													X"74",  --t
													X"65",  --e
													X"64",  --d
													X"20",  --
													X"53",  --S
													X"65",  --e
													X"63",  --c
													X"75",  --u
													X"72",  --r
													X"69",  --i
													X"74",  --t
													X"79",  --y
													
													X"0A",  --\n
													X"0A",  --\n
													X"0D"); --\r
															  
--Button press string definition.
constant BTN0_STR : CHAR_ARRAY(0 to 40) :=     (	X"44",  --D
													X"65",  --e
													X"66",  --f
													X"61",  --a
													X"75",  --u
													X"6C",  --l
													X"74",  --t
													X"20",  --
													X"50",  --P
													X"6C",  --l
													X"61",  --a
													X"69",  --i
													X"6E",  --n
													X"74",  --t
													X"65",  --e
													X"78",  --x
													X"74",  --t
													
													X"0A",  --\n
													X"0D",  --\r
													
													X"30",  --0
													X"30",  --0
													X"30",  --0
													X"30",  --0
													X"20",  --
													X"30",  --0
													X"30",  --0
													X"30",  --0
													X"30",  --0
													X"20",  --
													X"30",  --0
													X"30",  --0
													X"30",  --0
													X"30",  --0
													X"20",  --
													X"30",  --0
													X"30",  --0
													X"30",  --0
													X"30",  --0
													
													X"0A",  --\n
													X"0A",  --\n
													X"0D"); --\r
															  
signal BTN1_STR : CHAR_ARRAY(0 to 39);
															  
constant BTN2_STR : CHAR_ARRAY(0 to 12) :=     (	X"45",  --E
													X"6E",  --n
													X"63",  --c
													X"72",  --r
													X"79",  --y
													X"70",  --p
													X"74",  --t
													X"69",  --i
													X"6F",  --o
													X"6E",  --n
													
													X"0A",  --\n
													X"0A",  --\n
													X"0D"); --\r
															  
signal BTN3_STR : CHAR_ARRAY(0 to 33);

--Contains the current string being sent over uart.
signal sendStr : CHAR_ARRAY(0 to (MAX_STR_LEN - 1));

--Contains the length of the current string being sent over uart.
signal strEnd : natural;

--Contains the index of the next character to be sent over uart
--within the sendStr variable.
signal strIndex : natural;

--Used to determine when a button press has occurred
signal btnReg : std_logic_vector (3 downto 0) := "0000";
signal btnDetect0 : std_logic;
signal btnDetect1 : std_logic;
signal btnDetect2 : std_logic;
signal btnDetect3 : std_logic;

--UART_TX_CTRL control signals
signal uartRdy : std_logic;
signal uartSend : std_logic := '0';
signal uartData : std_logic_vector (7 downto 0):= "00000000";
signal uartTX : std_logic;

--Current uart state signal
signal uartState : UART_STATE_TYPE := RST_REG;

--Debounced btn signals used to prevent single button presses
--from being interpreted as multiple button presses.
signal btnDeBnc : std_logic_vector(3 downto 0);

--this counter counts the amount of time paused in the UART reset state
signal reset_cntr : std_logic_vector (17 downto 0) := (others=>'0');

--AES signals
signal key			: std_logic_vector (63 downto 0);
signal plain		: std_logic_vector (63 downto 0);
signal cipher		: std_logic_vector (63 downto 0);
signal cipher_char	: std_logic_vector (127 downto 0);

--RNG signals
signal rng_rst		: std_logic;
signal rnd64		: std_logic_vector (63 downto 0);
signal rnd4			: std_logic_vector (3 downto 0);
signal rnd_char		: std_logic_vector (127 downto 0);

begin

----------------------------------------------------------
------                   AES                       -------
----------------------------------------------------------

key <= x"FEDCBA9876543210";

Inst_RNG4: RNG4 port map(
		clk	=> CLK,
		rst	=> rng_rst,
		rnd	=> rnd4
	);
	
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-------------------------------------------- MODIFY HERE -------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------

Inst_AES444: AES port map(
		plaintext => plain,
		key => key,
		ciphertext => cipher
	);
	
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
	
Inst_Array_to_Char_Cipher: Array_to_Char port map(
		array_in	=> cipher,
		char_out	=> cipher_char
	);
	
Inst_RNG64: RNG64 port map(
		clk	=> CLK,
		rst	=> rng_rst,
		rnd	=> rnd64
	);
	
Inst_Array_to_Char_RND: Array_to_Char port map(
		array_in	=> rnd64,
		char_out	=> rnd_char
	);

----------------------------------------------------------
------              Button Control                 -------
----------------------------------------------------------

BTN1_STR <=    (	X"52",  --R
					X"61",  --a
					X"6E",  --n
					X"64",  --d
					X"6F",  --o
					X"6D",  --m
					X"20",  --
					X"50",  --P
					X"6C",  --l
					X"61",  --a
					X"69",  --i
					X"6E",  --n
					X"74",  --t
					X"65",  --e
					X"78",  --x
					X"74",  --t
					
					X"0A",  --\n
					X"0D",  --\r
					
					-- Converted Random
					rnd_char(127 downto 120),
					rnd_char(119 downto 112),
					rnd_char(111 downto 104),
					rnd_char(103 downto 096),
					X"20",  --
					rnd_char(095 downto 088),
					rnd_char(087 downto 080),
					rnd_char(079 downto 072),
					rnd_char(071 downto 064),
					X"20",  --
					rnd_char(063 downto 056),
					rnd_char(055 downto 048),
					rnd_char(047 downto 040),
					rnd_char(039 downto 032),
					X"20",  --
					rnd_char(031 downto 024),
					rnd_char(023 downto 016),
					rnd_char(015 downto 008),
					rnd_char(007 downto 000),
					
					X"0A",  --\n
					X"0A",  --\n
					X"0D"); --\r

BTN3_STR <=    (	X"43",  --C
					X"69",  --i
					X"70",  --p
					X"68",  --h
					X"65",  --e
					X"72",  --r
					X"74",  --t
					X"65",  --e
					X"78",  --x
					X"74",  --t
					
					X"0A",  --\n
					X"0D",  --\r
					
					-- Converted Ciphertext
					cipher_char(127 downto 120),
					cipher_char(119 downto 112),
					cipher_char(111 downto 104),
					cipher_char(103 downto 096),
					X"20",  --
					cipher_char(095 downto 088),
					cipher_char(087 downto 080),
					cipher_char(079 downto 072),
					cipher_char(071 downto 064),
					X"20",  --
					cipher_char(063 downto 056),
					cipher_char(055 downto 048),
					cipher_char(047 downto 040),
					cipher_char(039 downto 032),
					X"20",  --
					cipher_char(031 downto 024),
					cipher_char(023 downto 016),
					cipher_char(015 downto 008),
					cipher_char(007 downto 000),
					
					X"0A",  --\n
					X"0A",  --\n
					X"0D"); --\r

--Buttons are debounced and their rising edges are detected
--to trigger UART messages

--Debounces btn signals 
Inst_btn_debounce: Debouncer 
    generic map(
        DEBNC_CLOCKS => (2**16),
        PORT_WIDTH => 4)
    port map(
		SIGNAL_I => BTN,
		CLK_I => CLK,
		SIGNAL_O => btnDeBnc
	);

--Registers the debounced button signals, for edge detection.
btn_reg_process : process (CLK)
begin
	if (rising_edge(CLK)) then
		btnReg <= btnDeBnc(3 downto 0);
	end if;
end process;

--btnDetect goes high for a single clock cycle when a btn press is
--detected. This triggers a UART message to begin being sent.
btnDetect0 <= '1' when (btnReg(0)='0' and btnDeBnc(0)='1') else '0';
				  
btnDetect1 <= '1' when (btnReg(1)='0' and btnDeBnc(1)='1') else '0';
				  
btnDetect2 <= '1' when (btnReg(2)='0' and btnDeBnc(2)='1') else '0';
				  
btnDetect3 <= '1' when (btnReg(3)='0' and btnDeBnc(3)='1') else '0';
				  
----------------------------------------------------------
------              UART Control                   -------
----------------------------------------------------------
--Messages are sent on reset and when a button is pressed.

--This counter holds the UART state machine in reset for ~2 milliseconds. This
--will complete transmission of any byte that may have been initiated during 
--FPGA configuration due to the UART_TX line being pulled low, preventing a 
--frame shift error from occurring during the first message.

process(CLK)
begin
  if (rising_edge(CLK)) then
    if ((reset_cntr = RESET_CNTR_MAX) or (uartState /= RST_REG)) then
      reset_cntr <= (others=>'0');
    else
      reset_cntr <= reset_cntr + 1;
    end if;
  end if;
end process;

--Next Uart state logic (states described above)
next_uartState_process : process (CLK)
begin
	if (rising_edge(CLK)) then
			
			case uartState is 
			when RST_REG =>
				if (reset_cntr = RESET_CNTR_MAX) then
				  uartState <= LD_INIT_STR;
				end if;
			when LD_INIT_STR =>
				uartState <= RNG_INI;
			when RNG_INI =>
				if (rng_rst = '0') then
					rng_rst <= '1';
				else
					rng_rst <= '0';
					uartState <= SEND_CHAR;
				end if;
			when SEND_CHAR =>
				uartState <= RDY_LOW;
			when RDY_LOW =>
				uartState <= WAIT_RDY;
			when WAIT_RDY =>
				if (uartRdy = '1') then
					if (strEnd = strIndex) then
						uartState <= WAIT_BTN;
					else
						uartState <= SEND_CHAR;
					end if;
				end if;
			when WAIT_BTN =>
				if (btnDetect0 = '1') then
					plain <= x"0000000000000000";
					uartState <= LD_BTN0_STR;
				end if;
				if (btnDetect1 = '1') then
					plain <= rnd64;
					uartState <= LD_BTN1_STR;
				end if;
				if (btnDetect2 = '1') then
					uartState <= LD_BTN2_STR;
				end if;
				if (btnDetect3 = '1') then
					uartState <= LD_BTN3_STR;
				end if;
			when LD_BTN0_STR =>
				uartState <= SEND_CHAR;
			when LD_BTN1_STR =>
				uartState <= SEND_CHAR;
			when LD_BTN2_STR =>
				uartState <= SEND_CHAR;
			when LD_BTN3_STR =>
				uartState <= SEND_CHAR;
			when others=> --should never be reached
				uartState <= RST_REG;
			end case;
		
	end if;
end process;

--Loads the sendStr and strEnd signals when a LD state is
--is reached.
string_load_process : process (CLK)
begin
	if (rising_edge(CLK)) then
		if (uartState = LD_INIT_STR) then
			sendStr(0 to 28) <= WELCOME_STR;
			strEnd <= WELCOME_STR_LEN;
		elsif (uartState = LD_BTN0_STR) then
			sendStr(0 to 40) <= BTN0_STR;
			strEnd <= BTN0_STR_LEN;
		elsif (uartState = LD_BTN1_STR) then
			sendStr(0 to 39) <= BTN1_STR;
			strEnd <= BTN1_STR_LEN;
		elsif (uartState = LD_BTN2_STR) then
			sendStr(0 to 12) <= BTN2_STR;
			strEnd <= BTN2_STR_LEN;
		elsif (uartState = LD_BTN3_STR) then
			sendStr(0 to 33) <= BTN3_STR;
			strEnd <= BTN3_STR_LEN;
		end if;
	end if;
end process;

--Controls the strIndex signal so that it contains the index
--of the next character that needs to be sent over uart
char_count_process : process (CLK)
begin
	if (rising_edge(CLK)) then
		if (uartState = LD_INIT_STR or uartState = LD_BTN0_STR or uartState = LD_BTN1_STR or uartState = LD_BTN2_STR or uartState = LD_BTN3_STR) then
			strIndex <= 0;
		elsif (uartState = SEND_CHAR) then
			strIndex <= strIndex + 1;
		end if;
	end if;
end process;

--Controls the UART_TX_CTRL signals
char_load_process : process (CLK)
begin
	if (rising_edge(CLK)) then
		if (uartState = SEND_CHAR) then
			uartSend <= '1';
			uartData <= sendStr(strIndex);
		else
			uartSend <= '0';
		end if;
	end if;
end process;

--Component used to send a byte of data over a UART line.
Inst_UART_TX_CTRL: UART_TX_CTRL port map(
		SEND => uartSend,
		DATA => uartData,
		CLK => CLK,
		READY => uartRdy,
		UART_TX => uartTX 
	);

UART_TXD <= uartTX;

end Behavioral;