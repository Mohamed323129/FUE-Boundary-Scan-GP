
-- VHDL Instantiation Created from source file BSR_out.vhd -- 17:12:45 12/14/2026
--
-- Notes: 
-- 1) This instantiation template has been automatically generated using types
-- std_logic and std_logic_vector for the ports of the instantiated module
-- 2) To use this template to instantiate this entity, cut-and-paste and then edit

	COMPONENT BSR_out
	PORT(
		TCK : IN std_logic;
		ShiftDR : IN std_logic;
		CaptureDR : IN std_logic;
		UpdateDR : IN std_logic;
		Mode : IN std_logic;
		SI : IN std_logic;
		CO : IN std_logic_vector(5 downto 0);          
		SO : OUT std_logic;
		SO_bus : OUT std_logic_vector(5 downto 0);
		PO : OUT std_logic_vector(5 downto 0)
		);
	END COMPONENT;

	Inst_BSR_out: BSR_out PORT MAP(
		TCK => ,
		ShiftDR => ,
		CaptureDR => ,
		UpdateDR => ,
		Mode => ,
		SI => ,
		CO => ,
		SO => ,
		SO_bus => ,
		PO => 
	);


