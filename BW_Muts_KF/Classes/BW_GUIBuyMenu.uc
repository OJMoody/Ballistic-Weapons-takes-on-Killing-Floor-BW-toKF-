class BW_GUIBuyMenu extends GUIBuyMenu;

var automated GUIButton AtelierTabButton;

function bool ButtonClicked(GUIComponent Sender)
{
    if (Sender == AtelierTabButton)
    {
        HandleParameters(PanelCaption[2], "OhHi!");
        return true;
    }

    return Super.ButtonClicked(Sender);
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