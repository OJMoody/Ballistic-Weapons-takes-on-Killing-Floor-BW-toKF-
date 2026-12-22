class BW_KFTab_Preferences extends MidGamePanel;

var automated GUISectionBackground i_BGPreferences;
var automated moCheckBox ch_UseBWHands;
var automated moCheckBox ch_AutoSwitchOnEmpty;

//=============================================================================
// INITIALIZATION
//=============================================================================

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local BW_KFPlayerController BWPC;

    Super.InitComponent(MyController, MyOwner);
	i_BGPreferences.ManageComponent(ch_AutoSwitchOnEmpty);

    i_BGPreferences.ManageComponent(ch_UseBWHands);

    BWPC = BW_KFPlayerController(PlayerOwner());

    if (BWPC != None)
	{
		ch_UseBWHands.SetComponentValue(BWPC.bUseBWHands, true);
		ch_AutoSwitchOnEmpty.SetComponentValue(BWPC.bAutoSwitchOnEmpty, true);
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
        WinHeight=0.25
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
		WinTop=0.22
		OnChange=InternalOnChange
		INIOption="@Internal"
		TabOrder=1
	End Object
	ch_AutoSwitchOnEmpty=AutoSwitchOnEmptyCheckbox

    WinTop=0.15
    WinLeft=0
    WinWidth=1
    WinHeight=0.72
    bAcceptsInput=False
}