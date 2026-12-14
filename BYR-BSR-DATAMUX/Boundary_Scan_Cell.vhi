
-- VHDL Instantiation Created from source file Boundary_Scan_Cell.vhd -- 17:12:40 12/14/2026
--
-- Notes: 
-- 1) This instantiation template has been automatically generated using types
-- std_logic and std_logic_vector for the ports of the instantiated module
-- 2) To use this template to instantiate this entity, cut-and-paste and then edit

	COMPONENT Boundary_Scan_Cell
	PORT(
		TCK : IN std_logic;
		ShiftDR : IN std_logic;
		CaptureDR : IN std_logic;
		UpdateDR : IN std_logic;
		Mode : IN std_logic;
		SI : IN std_logic;
		PI : IN std_logic;          
		SO : OUT std_logic;
		PO : OUT std_logic
		);
	END COMPONENT;

	Inst_Boundary_Scan_Cell: Boundary_Scan_Cell PORT MAP(
		TCK => ,
		ShiftDR => ,
		CaptureDR => ,
		UpdateDR => ,
		Mode => ,
		SI => ,
		PI => ,
		SO => ,
		PO => 
	);


