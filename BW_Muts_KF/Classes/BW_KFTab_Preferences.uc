class BW_KFTab_Preferences extends MidGamePanel;

var automated GUISectionBackground i_BGPreferences;
var automated moCheckBox ch_UseBWHands;
var automated moCheckBox ch_AutoSwitchOnEmpty;
var automated moComboBox co_WeaponModeMemory;
var automated moComboBox co_SlotMemoryMode;

//=============================================================================
// INITIALIZATION
//=============================================================================

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local BW_KFPlayerController BWPC;

    Super.InitComponent(MyController, MyOwner);

    i_BGPreferences.ManageComponent(ch_AutoSwitchOnEmpty);
    i_BGPreferences.ManageComponent(ch_UseBWHands);
    i_BGPreferences.ManageComponent(co_WeaponModeMemory);
	i_BGPreferences.ManageComponent(co_SlotMemoryMode);

    // Add the available weapon mode memory options.
    co_WeaponModeMemory.AddItem("Standard");
    co_WeaponModeMemory.AddItem("Session - Last Saved");
    co_WeaponModeMemory.AddItem("Global - Last Saved");
	co_SlotMemoryMode.AddItem("Standard");
	co_SlotMemoryMode.AddItem("Session - Last Saved");
	co_SlotMemoryMode.AddItem("Global - Last Saved");

    BWPC = BW_KFPlayerController(PlayerOwner());

    if (BWPC != None)
    {
        ch_UseBWHands.SetComponentValue(BWPC.bUseBWHands, true);
        ch_AutoSwitchOnEmpty.SetComponentValue(BWPC.bAutoSwitchOnEmpty, true);

        if (BWPC.WeaponModeMemory > 2)
            BWPC.WeaponModeMemory = 0;

        co_WeaponModeMemory.SetIndex(BWPC.WeaponModeMemory);
		
		if (BWPC.SlotMemoryMode > 2)
			BWPC.SlotMemoryMode = 0;

		co_SlotMemoryMode.SetIndex(BWPC.SlotMemoryMode);
    }
}


//=============================================================================
// PREFERENCE CHANGES
//=============================================================================

function InternalOnChange(GUIComponent Sender)
{
    local BW_KFPlayerController BWPC;
    local BW_PlayerReplicationInfo BWPRI;
    local BallisticWeapon BW;

	if (Sender == co_SlotMemoryMode)
	{
		BWPC = BW_KFPlayerController(PlayerOwner());

		if (BWPC != None)
		{
			BWPC.SlotMemoryMode = co_SlotMemoryMode.GetIndex();
			BWPC.SaveConfig();
		}

		return;
	}

	if (Sender == co_WeaponModeMemory)
    {
        BWPC = BW_KFPlayerController(PlayerOwner());

        if (BWPC != None)
        {
            BWPC.WeaponModeMemory = co_WeaponModeMemory.GetIndex();
			BWPC.SaveConfig();

			BWPRI = BW_PlayerReplicationInfo(BWPC.PlayerReplicationInfo);

			if (BWPRI != None)
				BWPRI.WeaponModeMemory = BWPC.WeaponModeMemory;

			BWPC.ServerSetWeaponModeMemory(BWPC.WeaponModeMemory);
        }

        return;
    }

    if (Sender == ch_AutoSwitchOnEmpty)
	{
		BWPC = BW_KFPlayerController(PlayerOwner());

		if (BWPC != None)
		{
			BWPC.bAutoSwitchOnEmpty = ch_AutoSwitchOnEmpty.IsChecked();
			BWPC.SaveConfig();
		}

		return;
	}

	if (Sender != ch_UseBWHands)
		return;

    BWPC = BW_KFPlayerController(PlayerOwner());

    if (BWPC == None)
        return;

    // Update and save the player's preference.
    BWPC.bUseBWHands = ch_UseBWHands.IsChecked();
    BWPC.SaveConfig();

    // Update the local player replication info.
    BWPRI = BW_PlayerReplicationInfo(BWPC.PlayerReplicationInfo);

    if (BWPRI != None)
        BWPRI.bUseBWHands = BWPC.bUseBWHands;

    // Refresh the currently equipped weapon immediately.
    if (BWPC.Pawn != None)
    {
        BW = BallisticWeapon(BWPC.Pawn.Weapon);

        if (BW != None)
            BW.HandleSleeveSwapping();
    }
}


defaultproperties
{
    //=============================================================
    // PREFERENCES BACKGROUND
    //=============================================================

    Begin Object Class=GUISectionBackground Name=BWPreferencesBG
        Caption="Weapon Appearance"
        WinWidth=0.50
        WinHeight=0.40
        WinLeft=0.25
        WinTop=0.08
        RenderWeight=0.1001
    End Object
    i_BGPreferences=BWPreferencesBG

    //=============================================================
    // BW HANDS
    //=============================================================

    Begin Object Class=moCheckBox Name=UseBWHandsCheckbox
        Caption="Use Ballistic Weapons hands"
        Hint="Use the Ballistic Weapons hand and sleeve system instead of the standard Killing Floor hands."
        CaptionWidth=0.955
        bSquare=True
        ComponentJustification=TXTA_Left
        WinWidth=0.42
        WinLeft=0.29
        WinTop=0.17
        OnChange=InternalOnChange
        INIOption="@Internal"
        TabOrder=0
    End Object
    ch_UseBWHands=UseBWHandsCheckbox
	
	//=============================================================
	// AUTO-SWITCH ON EMPTY
	//=============================================================

	Begin Object Class=moCheckBox Name=AutoSwitchOnEmptyCheckbox
		Caption="Auto-Switch on Empty"
		Hint="Automatically switch to another weapon when the current weapon runs out of ammunition."
		CaptionWidth=0.955
		bSquare=True
		ComponentJustification=TXTA_Left
		WinWidth=0.42
		WinLeft=0.29
		WinTop=0.195
		OnChange=InternalOnChange
		INIOption="@Internal"
		TabOrder=1
	End Object
	ch_AutoSwitchOnEmpty=AutoSwitchOnEmptyCheckbox
	
	//=============================================================
    // WEAPON MODE MEMORY
    //=============================================================

    Begin Object Class=moComboBox Name=WeaponModeMemoryCombo
        Caption="Weapon Mode Memory"
        Hint="Choose whether weapon firing modes use their standard settings or remember your last selected mode."
        CaptionWidth=0.55
        ComponentJustification=TXTA_Left
        WinWidth=0.42
        WinLeft=0.29
        WinTop=0.22
        OnChange=InternalOnChange
        INIOption="@Internal"
        TabOrder=2
    End Object
    co_WeaponModeMemory=WeaponModeMemoryCombo
	
	//=============================================================
	// SLOT MEMORY MODE
	//=============================================================

	Begin Object Class=moComboBox Name=SlotMemoryModeCombo
		Caption="Slot Memory Mode"
		Hint="Choose whether custom weapon inventory slots are reset, remembered for the session, or saved globally."
		CaptionWidth=0.55
		ComponentJustification=TXTA_Left
		WinWidth=0.42
		WinLeft=0.29
		WinTop=0.245
		OnChange=InternalOnChange
		INIOption="@Internal"
		TabOrder=3
	End Object
	co_SlotMemoryMode=SlotMemoryModeCombo

    WinTop=0.15
    WinLeft=0
    WinWidth=1
    WinHeight=0.72
    bAcceptsInput=False
}