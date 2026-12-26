class BW_KFTab_Preferences extends MidGamePanel;

var automated GUISectionBackground i_BGControls;
var automated GUISectionBackground i_BGGameplay;
var automated GUISectionBackground i_BGVisual;

var automated moCheckBox ch_UseBWHands;
var automated moCheckBox ch_AutoSwitchOnEmpty;
var automated moComboBox co_WeaponModeMemory;
var automated moComboBox co_SlotMemoryMode;

var automated moCheckBox ch_UseCustomControls;
var automated GUIButton b_ClearCustomControls;
var automated GUILabel l_WeaponModeKey;
var automated GUILabel l_MeleeFireKey;
var automated BW_KeyBindEdit eb_WeaponModeKey;
var automated BW_KeyBindEdit eb_MeleeFireKey;

//=============================================================================
// INITIALIZATION
//=============================================================================

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local BW_KFPlayerController BWPC;

    Super.InitComponent(MyController, MyOwner);

    // Ballistic Controls
    i_BGControls.ManageComponent(ch_UseCustomControls);
    i_BGControls.ManageComponent(b_ClearCustomControls);

    // Gameplay Preferences
    i_BGGameplay.ManageComponent(ch_AutoSwitchOnEmpty);
    i_BGGameplay.ManageComponent(co_WeaponModeMemory);
    i_BGGameplay.ManageComponent(co_SlotMemoryMode);

    // Visual Preferences
    i_BGVisual.ManageComponent(ch_UseBWHands);
	
	 //=============================================================
    // BALLISTIC CONTROLS LAYOUT
    //=============================================================

    // Weapon Mode
	l_WeaponModeKey.WinLeft = 0.075;
	l_WeaponModeKey.WinTop = 0.195;
	l_WeaponModeKey.WinWidth = 0.12;
	l_WeaponModeKey.WinHeight = 0.025;

	eb_WeaponModeKey.WinLeft = 0.20;
	eb_WeaponModeKey.WinTop = 0.195;
	eb_WeaponModeKey.WinWidth = 0.085;
	eb_WeaponModeKey.WinHeight = 0.025;

	// Melee Fire - 3 spacing below Weapon Mode
	l_MeleeFireKey.WinLeft = 0.075;
	l_MeleeFireKey.WinTop = 0.25;
	l_MeleeFireKey.WinWidth = 0.12;
	l_MeleeFireKey.WinHeight = 0.025;

	eb_MeleeFireKey.WinLeft = 0.20;
	eb_MeleeFireKey.WinTop = 0.25;
	eb_MeleeFireKey.WinWidth = 0.085;
	eb_MeleeFireKey.WinHeight = 0.025;

    // Weapon Mode Memory options
    co_WeaponModeMemory.AddItem("Standard");
    co_WeaponModeMemory.AddItem("Session - Last Saved");
    co_WeaponModeMemory.AddItem("Global - Last Saved");

    // Slot Memory Mode options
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

        // Custom Controls
        ch_UseCustomControls.SetComponentValue(BWPC.bUseCustomControls, true);

        eb_WeaponModeKey.SetKey(BWPC.CustomWeaponModeKey);
        eb_MeleeFireKey.SetKey(BWPC.CustomMeleeFireKey);
    }
}


//=============================================================================
// CUSTOM CONTROLS
//=============================================================================

function InternalOnKeyChanged(GUIComponent Sender)
{
    local BW_KFPlayerController BWPC;

    BWPC = BW_KFPlayerController(PlayerOwner());

    if (BWPC == None)
        return;

    if (Sender == eb_WeaponModeKey)
        BWPC.CustomWeaponModeKey = eb_WeaponModeKey.KeyCode;
    else if (Sender == eb_MeleeFireKey)
        BWPC.CustomMeleeFireKey = eb_MeleeFireKey.KeyCode;
    else
        return;

    BWPC.SaveConfig();
}

function bool ClearCustomControls(GUIComponent Sender)
{
    local BW_KFPlayerController BWPC;

    BWPC = BW_KFPlayerController(PlayerOwner());

    if (BWPC == None)
        return true;

    BWPC.CustomWeaponModeKey = 0;
    BWPC.CustomMeleeFireKey = 0;
    BWPC.SaveConfig();

    eb_WeaponModeKey.SetKey(0);
    eb_MeleeFireKey.SetKey(0);

    return true;
}


//=============================================================================
// PREFERENCE CHANGES
//=============================================================================

function InternalOnChange(GUIComponent Sender)
{
    local BW_KFPlayerController BWPC;
    local BW_PlayerReplicationInfo BWPRI;
    local BallisticWeapon BW;

    if (Sender == ch_UseCustomControls)
    {
        BWPC = BW_KFPlayerController(PlayerOwner());

        if (BWPC != None)
        {
            BWPC.bUseCustomControls = ch_UseCustomControls.IsChecked();
            BWPC.SaveConfig();
        }

        return;
    }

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


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    //=============================================================
    // BALLISTIC CONTROLS BACKGROUND
    //=============================================================

    Begin Object Class=GUISectionBackground Name=BWControlsBG
        Caption="Ballistic Controls"
        WinWidth=0.30
        WinHeight=0.42
        WinLeft=0.025
        WinTop=0.08
        RenderWeight=0.1001
    End Object
    i_BGControls=BWControlsBG

    //=============================================================
    // GAMEPLAY PREFERENCES BACKGROUND
    //=============================================================

    Begin Object Class=GUISectionBackground Name=BWGameplayBG
        Caption="Gameplay Preferences"
        WinWidth=0.30
        WinHeight=0.42
        WinLeft=0.35
        WinTop=0.08
        RenderWeight=0.1001
    End Object
    i_BGGameplay=BWGameplayBG

    //=============================================================
    // VISUAL PREFERENCES BACKGROUND
    //=============================================================

    Begin Object Class=GUISectionBackground Name=BWVisualBG
        Caption="Visual Preferences"
        WinWidth=0.30
        WinHeight=0.42
        WinLeft=0.675
        WinTop=0.08
        RenderWeight=0.1001
    End Object
    i_BGVisual=BWVisualBG

    //=============================================================
    // CUSTOM CONTROLS CHECKBOX
    //=============================================================

    Begin Object Class=moCheckBox Name=UseCustomControlsCheckbox
        Caption="Use Custom Controls"
        Hint="Enable custom key assignments. Custom controls take priority over standard Killing Floor bindings."
        CaptionWidth=0.955
        bSquare=True
        ComponentJustification=TXTA_Left
        WinWidth=0.26
        WinLeft=0.045
        WinTop=0.17
        OnChange=InternalOnChange
        INIOption="@Internal"
        TabOrder=0
    End Object
    ch_UseCustomControls=UseCustomControlsCheckbox

    //=============================================================
    // WEAPON MODE KEY
    //=============================================================

    Begin Object Class=GUILabel Name=WeaponModeKeyLabel
		Caption="Weapon Mode"
		WinWidth=0.12
		WinHeight=0.025
		WinLeft=0.045
		WinTop=0.395
		TextColor=(R=255,G=255,B=255,A=255)
	End Object
    l_WeaponModeKey=WeaponModeKeyLabel

    Begin Object Class=BW_KeyBindEdit Name=WeaponModeKeyEdit
		WinWidth=0.10
		WinHeight=0.025
		WinLeft=0.18
		WinTop=0.395
		TabOrder=1
		OnKeyChanged=InternalOnKeyChanged
	End Object
    eb_WeaponModeKey=WeaponModeKeyEdit

    //=============================================================
    // MELEE FIRE KEY
    //=============================================================

    Begin Object Class=GUILabel Name=MeleeFireKeyLabel
        Caption="Melee Fire"
        WinWidth=0.12
        WinHeight=0.025
        WinLeft=0.045
        WinTop=0.44
        TextColor=(R=255,G=255,B=255,A=255)
    End Object
    l_MeleeFireKey=MeleeFireKeyLabel

    Begin Object Class=BW_KeyBindEdit Name=MeleeFireKeyEdit
		WinWidth=0.10
		WinHeight=0.025
		WinLeft=0.18
		WinTop=0.44
		TabOrder=2
		OnKeyChanged=InternalOnKeyChanged
    End Object
    eb_MeleeFireKey=MeleeFireKeyEdit

    //=============================================================
    // CLEAR CUSTOM CONTROLS
    //=============================================================

    Begin Object Class=GUIButton Name=ClearCustomControlsButton
        Caption="Clear Custom Controls"
        WinWidth=0.27
        WinHeight=0.03
        WinLeft=0.04
        WinTop=0.35
        OnClick=ClearCustomControls
        TabOrder=3
    End Object
    b_ClearCustomControls=ClearCustomControlsButton

    //=============================================================
    // AUTO-SWITCH ON EMPTY
    //=============================================================

    Begin Object Class=moCheckBox Name=AutoSwitchOnEmptyCheckbox
        Caption="Auto-Switch on Empty"
        Hint="Automatically switch to another weapon when the current weapon runs out of ammunition."
        CaptionWidth=0.955
        bSquare=True
        ComponentJustification=TXTA_Left
        WinWidth=0.27
        WinLeft=0.37
        WinTop=0.17
        OnChange=InternalOnChange
        INIOption="@Internal"
        TabOrder=4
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
        WinWidth=0.27
        WinLeft=0.37
        WinTop=0.195
        OnChange=InternalOnChange
        INIOption="@Internal"
        TabOrder=5
    End Object
    co_WeaponModeMemory=WeaponModeMemoryCombo

    //=============================================================
    // SLOT MEMORY MODE
    //=============================================================

    Begin Object Class=moComboBox Name=SlotMemoryModeCombo
        Caption="Slot Mode Memory"
        Hint="Choose whether custom weapon inventory slots are reset, remembered for the session, or saved globally."
        CaptionWidth=0.55
        ComponentJustification=TXTA_Left
        WinWidth=0.27
        WinLeft=0.37
        WinTop=0.22
        OnChange=InternalOnChange
        INIOption="@Internal"
        TabOrder=6
    End Object
    co_SlotMemoryMode=SlotMemoryModeCombo

    //=============================================================
    // BW HANDS
    //=============================================================

    Begin Object Class=moCheckBox Name=UseBWHandsCheckbox
        Caption="Use Classic BW hands"
        Hint="Use the Ballistic Weapons hand and sleeve system instead of the standard Killing Floor hands."
        CaptionWidth=0.955
        bSquare=True
        ComponentJustification=TXTA_Left
        WinWidth=0.27
        WinLeft=0.695
        WinTop=0.17
        OnChange=InternalOnChange
        INIOption="@Internal"
        TabOrder=7
    End Object
    ch_UseBWHands=UseBWHandsCheckbox

    //=============================================================
    // PANEL
    //=============================================================

    WinTop=0.15
    WinLeft=0
    WinWidth=1
    WinHeight=0.72
    bAcceptsInput=False
}