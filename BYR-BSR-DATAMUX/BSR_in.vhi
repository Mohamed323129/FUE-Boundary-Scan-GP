
-- VHDL Instantiation Created from source file BSR_in.vhd -- 17:13:19 12/14/2026
--
-- Notes: 
-- 1) This instantiation template has been automatically generated using types
-- std_logic and std_logic_vector for the ports of the instantiated module
-- 2) To use this template to instantiate this entity, cut-and-paste and then edit

	COMPONENT BSR_in
	PORT(
		TCK : IN std_logic;
		ShiftDR : IN std_logic;
		CaptureDR : IN std_logic;
		UpdateDR : IN std_logic;
		Mode : IN std_logic;
		SI : IN std_logic;
		PI : IN std_logic_vector(8 downto 0);          
		SO : OUT std_logic;
		SO_bus : OUT std_logic_vector(8 downto 0);
		CI : OUT std_logic_vector(8 downto 0)
		);
	END COMPONENT;

	Inst_BSR_in: BSR_in PORT MAP(
		TCK => ,
		ShiftDR => ,
		CaptureDR => ,
		UpdateDR => ,
		Mode => ,
		SI => ,
		PI => ,
		SO => ,
		SO_bus => ,
		CI => 
	);


