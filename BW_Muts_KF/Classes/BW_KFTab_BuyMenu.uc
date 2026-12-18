class BW_KFTab_BuyMenu extends KFTab_BuyMenu;

var class<BallisticHandGrenade> CurrentGrenadeClass;
var class<BallisticHandGrenade> PendingGrenadeClass;
var array< class<BallisticHandGrenade> > GrenadeClasses;
var int PendingGrenadeIndex;
var bool bGrenadeSelectionConfirmed;
var int GrenadeSelectionConfirmedWave;
var array< class<BallisticHandGrenade> > AllGrenadeClasses;

function ShowPanel(bool bShow)
{
    local int i, PistolIndex;

	Super(UT2K4TabPanel).ShowPanel(bShow);
	bClosed = false;

    if (!bShow || InvSelect == None || InvSelect.List == None)
        return;

    PistolIndex = -1;

    // Find the player's Single or Dual pistol, skipping empty slots.
    for (i = 0; i < InvSelect.List.MyBuyables.Length; i++)
    {
        if (InvSelect.List.MyBuyables[i] == None)
            continue;

        if (InvSelect.List.MyBuyables[i].ItemWeaponClass == class'Single'
            || InvSelect.List.MyBuyables[i].ItemWeaponClass == class'Dualies')
        {
            PistolIndex = i;
            break;
        }
    }

    // If no pistol is found, select the first valid inventory item.
    if (PistolIndex < 0)
    {
        for (i = 0; i < InvSelect.List.MyBuyables.Length; i++)
        {
            if (InvSelect.List.MyBuyables[i] != None)
            {
                PistolIndex = i;
                break;
            }
        }
    }

    if (PistolIndex >= 0)
    {
        TheBuyable = InvSelect.List.MyBuyables[PistolIndex];
        InvSelect.List.Index = PistolIndex;
    }
    else
    {
        TheBuyable = None;
        InvSelect.List.Index = -1;
    }

    if (KFPlayerController(PlayerOwner()) != None)
        KFPlayerController(PlayerOwner()).bDoTraderUpdate = true;

    LastBuyable = TheBuyable;

    InvSelect.SetPosition(InvBG.WinLeft + 7.0 / float(Controller.ResX),
                          InvBG.WinTop + 55.0 / float(Controller.ResY),
                          InvBG.WinWidth - 15.0 / float(Controller.ResX),
                          InvBG.WinHeight - 45.0 / float(Controller.ResY),
                          true);

    SaleSelect.SetPosition(SaleBG.WinLeft + 7.0 / float(Controller.ResX),
                           SaleBG.WinTop + 55.0 / float(Controller.ResY),
                           SaleBG.WinWidth - 15.0 / float(Controller.ResX),
                           SaleBG.WinHeight - 63.0 / float(Controller.ResY),
                           true);
}

function DoBuy()
{
    if (KFPawn(PlayerOwner().Pawn) != None)
    {
        if (TheBuyable == None)
            return;

        // Grenades purchase ammunition, not another weapon.
        if (class<BallisticHandGrenade>(TheBuyable.ItemWeaponClass) != None)
        {
            DoBuyGrenade(false);
        }
        else if (class<Potato>(TheBuyable.ItemPickupClass) != None)
        {
            if (PlayerOwner().SteamStatsAndAchievements.DoPotato())
                KFPawn(PlayerOwner().Pawn).ServerBuyPotato();
        }
        else
        {
            KFPawn(PlayerOwner().Pawn).ServerBuyWeapon(TheBuyable.ItemWeaponClass, TheBuyable.ItemWeight);
        }

        MakeSomeBuyNoise();

        SaleSelect.List.SetIndex(-1);
        SaleSelect.List.BuyableToDisplay = None;
        TheBuyable = None;
        LastBuyable = None;

        UpdateBuySellButtons();
    }
}

function RebuildGrenadeClasses()
{
    local int i;
    local Mut_BallisticWeapons BWMutator;

    GrenadeClasses.Remove(0, GrenadeClasses.Length);

    foreach PlayerOwner().DynamicActors(class'Mut_BallisticWeapons', BWMutator)
        break;

    if (BWMutator == None)
        return;

    for (i = 0; i < AllGrenadeClasses.Length; i++)
    {
        if (AllGrenadeClasses[i] == None)
            continue;

        if (BWMutator.IsGrenadeClassAllowed(AllGrenadeClasses[i]))
        {
            GrenadeClasses[GrenadeClasses.Length] = AllGrenadeClasses[i];
        }
    }

    if (PendingGrenadeClass != None)
    {
        PendingGrenadeIndex = FindGrenadeIndex(PendingGrenadeClass);

        if (PendingGrenadeIndex < 0 && GrenadeClasses.Length > 0)
        {
            PendingGrenadeIndex = 0;
            PendingGrenadeClass = GrenadeClasses[0];
        }
    }
    else if (GrenadeClasses.Length > 0)
    {
        PendingGrenadeIndex = 0;
        PendingGrenadeClass = GrenadeClasses[0];
    }
}

function FilterGrenadeClasses(Mut_BallisticWeapons BWMutator)
{
    local int i;

    if (BWMutator == None)
        return;

    // Remove grenades that are unavailable in this edition.
    for (i = GrenadeClasses.Length - 1; i >= 0; i--)
    {
        if (!BWMutator.IsGrenadeClassAllowed(GrenadeClasses[i]))
            GrenadeClasses.Remove(i, 1);
    }

    // Make sure the pending selection is still valid.
    if (PendingGrenadeClass != None)
    {
        PendingGrenadeIndex = FindGrenadeIndex(PendingGrenadeClass);

        if (PendingGrenadeIndex < 0)
        {
            PendingGrenadeClass = GetCurrentGrenadeClass();
            PendingGrenadeIndex = FindGrenadeIndex(PendingGrenadeClass);
        }
    }
}

function GUIBuyable BuildGrenadeBuyable(class<BallisticHandGrenade> GrenadeClass)
{
    local GUIBuyable GrenadeBuyable;
    local class<KFWeaponPickup> GrenadePickup;

    if (GrenadeClass == None)
        return None;

    GrenadePickup = class<KFWeaponPickup>(GrenadeClass.default.PickupClass);

    if (GrenadePickup == None)
        return None;

    GrenadeBuyable = new class'GUIBuyable';

    GrenadeBuyable.ItemName = GrenadeClass.default.ItemName;
	GrenadeBuyable.ItemDescription = GrenadeClass.default.Description;
	GrenadeBuyable.ItemImage = GrenadeClass.default.TraderInfoTexture;
    GrenadeBuyable.ItemWeaponClass = GrenadeClass;
    GrenadeBuyable.ItemPickupClass = GrenadePickup;
    GrenadeBuyable.ItemAmmoClass = GrenadeClass.default.FireModeClass[0].default.AmmoClass;
    GrenadeBuyable.ItemCost = 0;
    GrenadeBuyable.ItemAmmoCost = GrenadePickup.default.AmmoCost;
    GrenadeBuyable.ItemWeight = GrenadeClass.default.Weight;
    GrenadeBuyable.ItemPower = GrenadePickup.default.PowerValue;
    GrenadeBuyable.ItemRange = GrenadePickup.default.RangeValue;
    GrenadeBuyable.ItemSpeed = GrenadePickup.default.SpeedValue;
    GrenadeBuyable.bSaleList = false;
    GrenadeBuyable.bSellable = false;

    return GrenadeBuyable;
}

function int FindGrenadeIndex(class<BallisticHandGrenade> GrenadeClass)
{
    local int i;

    for (i = 0; i < GrenadeClasses.Length; i++)
    {
        if (GrenadeClasses[i] == GrenadeClass)
            return i;
    }

    return -1;
}

function UpdateGrenadeSelectionControls()
{
    local BW_GUIBuyWeaponInfoPanel GrenadeInfoPanel;
    local KFGameReplicationInfo KFGRI;
    local bool bIsGrenade;

    if (bGrenadeSelectionConfirmed && PlayerOwner() != None)
    {
        KFGRI = KFGameReplicationInfo(PlayerOwner().GameReplicationInfo);

        if (KFGRI != None && KFGRI.WaveNumber != GrenadeSelectionConfirmedWave)
            bGrenadeSelectionConfirmed = false;
    }

    GrenadeInfoPanel = BW_GUIBuyWeaponInfoPanel(ItemInfo);

    if (GrenadeInfoPanel == None)
        return;

    bIsGrenade = TheBuyable != None
        && class<BallisticHandGrenade>(TheBuyable.ItemWeaponClass) != None;

    GrenadeInfoPanel.SetGrenadeSelectionMode(bIsGrenade);
}

function ConfirmGrenadeSelection()
{
    local BW_KFPawn BWPawn;
    local KFGameReplicationInfo KFGRI;

    if (bGrenadeSelectionConfirmed || PendingGrenadeClass == None)
        return;

    if (PlayerOwner() == None || PlayerOwner().Pawn == None)
        return;

    BWPawn = BW_KFPawn(PlayerOwner().Pawn);

    if (BWPawn == None)
        return;

    BWPawn.ServerSelectGrenadeClass(PendingGrenadeClass);

	if (KFPlayerController(PlayerOwner()) != None)
		KFPlayerController(PlayerOwner()).bDoTraderUpdate = true;

    KFGRI = KFGameReplicationInfo(PlayerOwner().GameReplicationInfo);

    if (KFGRI != None)
        GrenadeSelectionConfirmedWave = KFGRI.WaveNumber;

    bGrenadeSelectionConfirmed = true;

    UpdateGrenadeSelectionControls();
}

function RefreshGrenadeDisplay()
{
    local GUIBuyable GrenadeBuyable;

    if (PendingGrenadeClass == None)
        return;

    GrenadeBuyable = BuildGrenadeBuyable(PendingGrenadeClass);

    if (GrenadeBuyable == None)
        return;

    TheBuyable = GrenadeBuyable;
    LastBuyable = GrenadeBuyable;

    ItemInfo.Display(GrenadeBuyable);
    SetInfoText();
    UpdatePanel();
    UpdateBuySellButtons();
}

function OnAnychange()
{
    Super.OnAnychange();
    UpdateGrenadeSelectionControls();
}

function UpdatePanel()
{
    Super.UpdatePanel();
    UpdateGrenadeSelectionControls();
}

function class<BallisticHandGrenade> GetCurrentGrenadeClass()
{
    local Inventory Inv;

    if (PlayerOwner() == None || PlayerOwner().Pawn == None)
        return None;

    for (Inv = PlayerOwner().Pawn.Inventory; Inv != None; Inv = Inv.Inventory)
    {
        if (BallisticHandGrenade(Inv) != None)
            return class<BallisticHandGrenade>(Inv.Class);
    }

    return None;
}

event Opened(GUIComponent Sender)
{
    local KFLevelRules KFLRules;
    local Mut_BallisticWeapons BWMutator;

    foreach PlayerOwner().DynamicActors(class'KFLevelRules', KFLRules)
        break;

    foreach PlayerOwner().DynamicActors(class'Mut_BallisticWeapons', BWMutator)
        break;

    if (BWMutator != None)
    {
        if (KFLRules != None)
            BWMutator.SetupBWTrader(KFLRules);
    }

    RebuildGrenadeClasses();

    Super.Opened(Sender);
}

function CycleGrenadeSelection(int Direction)
{
    local BW_GUIBuyWeaponInfoPanel GrenadeInfoPanel;

    GrenadeInfoPanel = BW_GUIBuyWeaponInfoPanel(ItemInfo);

    if (GrenadeInfoPanel == None || GrenadeClasses.Length == 0)
        return;
		
	if (bGrenadeSelectionConfirmed)
		return;
		
    if (Direction < 0)
    {
        PendingGrenadeIndex--;

        if (PendingGrenadeIndex < 0)
            PendingGrenadeIndex = GrenadeClasses.Length - 1;
    }
    else
    {
        PendingGrenadeIndex++;

        if (PendingGrenadeIndex >= GrenadeClasses.Length)
            PendingGrenadeIndex = 0;
    }

    PendingGrenadeClass = GrenadeClasses[PendingGrenadeIndex];
	
	GrenadeInfoPanel.Display(BuildGrenadeBuyable(PendingGrenadeClass));

    // The pending class changes here.
    // The actual inventory grenade remains unchanged.
}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local BW_GUIBuyWeaponInfoPanel GrenadeInfoPanel;

    Super.InitComponent(MyController, MyOwner);

    GrenadeInfoPanel = BW_GUIBuyWeaponInfoPanel(ItemInfo);

    if (GrenadeInfoPanel != None)
        GrenadeInfoPanel.BuyMenuTab = Self;
}

function GetUpdatedBuyable(optional bool bSetInvIndex)
{
    local int i;

    if (LastBuyable == None)
        return;

    InvSelect.List.UpdateMyBuyables();

    for (i = 0; i < InvSelect.List.MyBuyables.Length; i++)
    {
        if (InvSelect.List.MyBuyables[i] == None)
            continue;

        if (InvSelect.List.MyBuyables[i].ItemWeaponClass == LastBuyable.ItemWeaponClass
            && InvSelect.List.MyBuyables[i].ItemAmmoClass == LastBuyable.ItemAmmoClass
            && InvSelect.List.MyBuyables[i].bIsVest == LastBuyable.bIsVest)
        {
            TheBuyable = InvSelect.List.MyBuyables[i];
            break;
        }
    }

    if (i >= InvSelect.List.MyBuyables.Length)
    {
        i = -1;
        TheBuyable = None;
    }

    if (bSetInvIndex)
        InvSelect.List.Index = i;
}

function int FindAmmoCost(Class<Ammunition> AClass)
{
    local Inventory CurInv;
    local KFWeapon MyWeapon;
    local class<KFWeaponPickup> MyPickup;
    local class<BallisticPickup> MyBallisticPickup;
    local float AmmoCost;

    for (CurInv = PlayerOwner().Pawn.Inventory; CurInv != None; CurInv = CurInv.Inventory)
    {
        if (MyWeapon == None && KFWeapon(CurInv) != None
            && (KFWeapon(CurInv).AmmoClass[0] == AClass
            || KFWeapon(CurInv).AmmoClass[1] == AClass))
        {
            MyWeapon = KFWeapon(CurInv);
        }
    }

    if (MyWeapon == None)
        return 99999;

    MyPickup = Class<KFWeaponPickup>(MyWeapon.PickupClass);

    if (MyPickup == None)
        return 99999;

    AmmoCost = MyPickup.default.AmmoCost;

    // Use the configured secondary ammunition price.
    if (MyWeapon.bHasSecondaryAmmo && MyWeapon.AmmoClass[1] == AClass)
    {
        MyBallisticPickup = Class<BallisticPickup>(MyPickup);

        if (MyBallisticPickup != None && MyBallisticPickup.default.SecondaryAmmoCost > 0)
            AmmoCost = MyBallisticPickup.default.SecondaryAmmoCost;
    }

    return int(AmmoCost);
}

defaultproperties
{
    Begin Object Class=BW_GUIBuyWeaponInfoPanel Name=ItemInf
        WinTop=0.193730
        WinLeft=0.332571
        WinWidth=0.333947
        WinHeight=0.489407
    End Object
    ItemInfo=ItemInf

    Begin Object class=BW_KFBuyMenuSaleListBox Name=SaleBox
        WinTop=0.064312
        WinLeft=0.672632
        WinWidth=0.325857
        WinHeight=0.674039
    End Object
    SaleSelect=SaleBox

    Begin Object class=BW_KFBuyMenuInvListBox Name=InventoryBox
        WinTop=0.070841
        WinLeft=0.000108
        WinWidth=0.328204
        WinHeight=0.521856
    End Object
    InvSelect=InventoryBox
	
	AllGrenadeClasses(0)=Class'BW_WD000_KF.Utility_NRP57Grenade_Main'
	AllGrenadeClasses(1)=Class'BW_WD000_KF.Utility_FP7Grenade_Main'
	AllGrenadeClasses(2)=Class'BW_WD000_KF.Utility_G28Aerosol_Main'
	AllGrenadeClasses(3)=Class'BW_WD000_KF.Utility_NRXGrenade_Main'
	AllGrenadeClasses(4)=Class'BW_WD000_KF.Utility_T10Grenade_Main'
}