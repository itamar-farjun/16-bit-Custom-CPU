library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cpu_fpga_top is
    Port (
        clk_100mhz : in  STD_LOGIC;
        reset      : in  STD_LOGIC;
        led        : out STD_LOGIC_VECTOR(3 downto 0)
    );
end cpu_fpga_top;

architecture Behavioral of cpu_fpga_top is

    component CPU_TopLevel is
        Port (
            clk          : in  STD_LOGIC;
            reset        : in  STD_LOGIC;
            Mem_Addr     : out STD_LOGIC_VECTOR(15 downto 0);
            Mem_Data_In  : in  STD_LOGIC_VECTOR(15 downto 0);
            Mem_Data_Out : out STD_LOGIC_VECTOR(15 downto 0);
            Mem_Read_Pin : out STD_LOGIC;
            Mem_Write_Pin: out STD_LOGIC
        );
    end component;

    signal mem_addr_wire : STD_LOGIC_VECTOR(15 downto 0);
    signal mem_read_wire : STD_LOGIC;
    
    -- Program ROM
    type memory_array is array (0 to 15) of STD_LOGIC_VECTOR(15 downto 0);
signal my_memory : memory_array := (
        0 => x"A100", -- LDI R1, 0 (load 0 into the first register)
        1 => x"A200", -- LDI R2, 0 (load 0 into the second register)
        2 => x"0120", -- ADD R1, R2 (0 + 0 = 0, so Z_Flag should be set here)
        3 => x"D005", -- JZ 5 (jump to address 5 only if the zero flag is set)
        4 => x"A209", -- Trap: LDI R2, 9 (reached only if the jump failed)
        5 => x"F000", -- HALT (stop)
        others => x"0000"
    );

    signal data_from_memory : STD_LOGIC_VECTOR(15 downto 0);

begin

    -- Read the ROM word at the address requested by the CPU
    data_from_memory <= my_memory(to_integer(unsigned(mem_addr_wire(3 downto 0)))) when mem_read_wire = '1' else x"0000";

    U_CPU: CPU_TopLevel
    port map (
        clk          => clk_100mhz,
        reset        => reset,
        Mem_Addr     => mem_addr_wire,
        Mem_Data_In  => data_from_memory, -- CPU connected to the program ROM
        Mem_Data_Out => open,
        Mem_Read_Pin => mem_read_wire,    -- memory read enable
        Mem_Write_Pin=> open
    );

    led <= mem_addr_wire(3 downto 0);

end Behavioral;
