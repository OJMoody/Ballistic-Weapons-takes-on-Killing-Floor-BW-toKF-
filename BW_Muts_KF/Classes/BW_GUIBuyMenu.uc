class BW_GUIBuyMenu extends GUIBuyMenu;

var automated GUIButton AtelierTabButton;

function bool ButtonClicked(GUIComponent Sender)
{
    if (Sender == AtelierTabButton)
    {
        SetAtelierWeightLayout(true);
        HandleParameters(PanelCaption[2], "OhHi!");
        return true;
    }

    if (Sender == StoreTabButton || Sender == PerkTabButton)
    {
        SetAtelierWeightLayout(false);
    }

    return Super.ButtonClicked(Sender);
}

event Opened(GUIComponent Sender)
{
    Super.Opened(Sender);

    // The shop opens on the standard Store tab.
    SetAtelierWeightLayout(false);
}

function SetAtelierWeightLayout(bool bAtelier)
{
    if (WeightBG != None)
    {
        if (bAtelier)
        {
            WeightBG.SetPosition(-0.004500, 0.934206, 0.336905, 0.065828, true);
        }
        else
        {
            WeightBG.SetPosition(0.001000, 0.934206, 0.663086, 0.065828, true);
        }
    }

    if (WeightIconBG != None)
    {
        WeightIconBG.SetPosition(0.006055, 0.942416, 0.041484, 0.054461, true);
    }

    if (WeightIcon != None)
    {
        WeightIcon.SetPosition(0.009961, 0.946166, 0.033672, 0.048992, true);
    }

    if (WeightBar != None)
    {
        if (bAtelier)
        {
            WeightBar.SetPosition(0.055266, 0.945302, 0.277139, 0.053896, true);
        }
        else
        {
            WeightBar.SetPosition(0.055266, 0.945302, 0.443888, 0.053896, true);
        }
    }
}


defaultproperties
{
    PanelClass(0)="BW_Muts_KF.BW_KFTab_BuyMenu"
    PanelClass(1)="KFGUI.KFTab_Perks"
    PanelClass(2)="BW_Muts_KF.BW_KFTab_Atelier"

    PanelCaption(0)="Store"
    PanelCaption(1)="Perks"
    PanelCaption(2)="Atelier"

    PanelHint(0)="Trade equipment and ammunition"
    PanelHint(1)="Select your current Perk"
    PanelHint(2)="Inspect weapons and customise camos"

    // PERKS TAB
    Begin Object Class=GUIButton Name=PerkTabB
        Caption="Perk"
        FontScale=FNS_Small
        WinTop=0.072762
        WinLeft=0.095
        WinWidth=0.050000
        WinHeight=0.022000
        OnClick=BW_GUIBuyMenu.ButtonClicked
        OnKeyEvent=PerkTabB.InternalOnKeyEvent
    End Object
    PerkTabButton=GUIButton'BW_Muts_KF.BW_GUIBuyMenu.PerkTabB'

    // STORE TAB
    Begin Object Class=GUIButton Name=StoreTabB
        Caption="Store"
        FontScale=FNS_Small
        WinTop=0.072762
        WinLeft=0.165
        WinWidth=0.050000
        WinHeight=0.022000
        OnClick=BW_GUIBuyMenu.ButtonClicked
        OnKeyEvent=StoreTabB.InternalOnKeyEvent
    End Object
    StoreTabButton=GUIButton'BW_Muts_KF.BW_GUIBuyMenu.StoreTabB'

    // ATELIER TAB
    Begin Object Class=GUIButton Name=AtelierTabB
        Caption="Atelier"
        FontScale=FNS_Small
        WinTop=0.072762
        WinLeft=0.235
        WinWidth=0.050000
        WinHeight=0.022000
        OnClick=BW_GUIBuyMenu.ButtonClicked
        OnKeyEvent=AtelierTabB.InternalOnKeyEvent
    End Object
    AtelierTabButton=GUIButton'BW_Muts_KF.BW_GUIBuyMenu.AtelierTabB'
}