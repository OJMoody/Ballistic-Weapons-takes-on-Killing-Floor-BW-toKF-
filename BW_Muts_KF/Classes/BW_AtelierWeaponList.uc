//=============================================================================
// Atelier weapon list
//=============================================================================
class BW_AtelierWeaponList extends GUIList;

//=============================================================================
// DISPLAY
//=============================================================================

var texture ItemBackgroundLeft;
var texture ItemBackgroundRight;

var texture SelectedItemBackgroundLeft;
var texture SelectedItemBackgroundRight;

var texture GroupBackground;
var texture ArrowBackground;
var texture ArrowHighlight;

var float ItemNameSpacing;
var float ItemBGYOffset;

var int MouseOverIndex;
var int MouseOverXIndex;

//=============================================================================
// ATELIER DATA
//=============================================================================

var array< class<BallisticWeapon> > WeaponClasses;
var array<texture> PerkTextures;
var array<byte> WeaponGroups;

// Row positions used for arrow interaction.
var array<float> RowX;
var array<float> RowY;
var array<float> RowWidth;
var array<float> RowHeight;

// Row types:
// 0 = Weapon
// 1 = Melee equipment (Stim / Welder)
// 2 = Grenade
// 3 = Section heading

var array<byte> ItemTypes;
var array<string> ItemNames;

var array< class<BallisticHandGrenade> > GrenadeClasses;

//=============================================================================
// DELEGATES
//=============================================================================

delegate OnGroupChanged(int ItemIndex, byte NewGroup);

//=============================================================================
// INITIALISATION
//=============================================================================

event InitComponent(
    GUIController MyController,
    GUIComponent MyOwner)
{
    Super.InitComponent(MyController, MyOwner);

    OnDrawItem = DrawAtelierItem;
    OnMousePressed = AtelierMousePressed;
}

//=============================================================================
// CLEAR ATELIER DATA
//=============================================================================

function ClearAtelierItems()
{
    Clear();

    WeaponClasses.Remove(0, WeaponClasses.Length);
    PerkTextures.Remove(0, PerkTextures.Length);
    WeaponGroups.Remove(0, WeaponGroups.Length);

    GrenadeClasses.Remove(0, GrenadeClasses.Length);

    ItemTypes.Remove(0, ItemTypes.Length);
    ItemNames.Remove(0, ItemNames.Length);

    RowX.Remove(0, RowX.Length);
    RowY.Remove(0, RowY.Length);
    RowWidth.Remove(0, RowWidth.Length);
    RowHeight.Remove(0, RowHeight.Length);
}

//=============================================================================
// ADD ATELIER ITEM
//=============================================================================

function AddAtelierItem(
    class<BallisticWeapon> WeaponClass,
    byte GroupNumber)
{
    local class<KFWeaponPickup> PickupClass;
    local texture PerkIcon;
    local int PerkIndex;
    local int i;

    if (WeaponClass == None)
        return;

    if (GroupNumber < 1)
        GroupNumber = 1;
    else if (GroupNumber > 5)
        GroupNumber = 5;

    PickupClass = class<KFWeaponPickup>(
        WeaponClass.default.PickupClass);

    PerkIcon = class'KFGui.KFBuyMenuSaleList'.default.NoPerkIcon;

    if (PickupClass != None)
    {
        PerkIndex = PickupClass.default.CorrespondingPerkIndex;

        if (PerkIndex >= 0 && PerkIndex < 7)
        {
            PerkIcon =
                class'KFGameType'.default.LoadedSkills[PerkIndex]
                .default.OnHUDIcon;
        }
    }

    i = ItemTypes.Length;

    WeaponClasses.Length = i + 1;
    PerkTextures.Length = i + 1;
    WeaponGroups.Length = i + 1;

    GrenadeClasses.Length = i + 1;

    ItemTypes.Length = i + 1;
    ItemNames.Length = i + 1;

    RowX.Length = i + 1;
    RowY.Length = i + 1;
    RowWidth.Length = i + 1;
    RowHeight.Length = i + 1;

    WeaponClasses[i] = WeaponClass;
    PerkTextures[i] = PerkIcon;
    WeaponGroups[i] = GroupNumber;

    GrenadeClasses[i] = None;

    ItemTypes[i] = 0;
    ItemNames[i] = WeaponClass.default.ItemName;

    Add(ItemNames[i]);
}

function AddAtelierSection(string SectionName)
{
    local int i;

    i = ItemTypes.Length;

    WeaponClasses.Length = i + 1;
    PerkTextures.Length = i + 1;
    WeaponGroups.Length = i + 1;

    GrenadeClasses.Length = i + 1;

    ItemTypes.Length = i + 1;
    ItemNames.Length = i + 1;

    RowX.Length = i + 1;
    RowY.Length = i + 1;
    RowWidth.Length = i + 1;
    RowHeight.Length = i + 1;

    WeaponClasses[i] = None;
    PerkTextures[i] = None;
    WeaponGroups[i] = 0;

    GrenadeClasses[i] = None;

    ItemTypes[i] = 3;
    ItemNames[i] = SectionName;

    Add(SectionName);
}


//=============================================================================
// UPDATE INVENTORY GROUP
//=============================================================================

function UpdateWeaponGroup(int ItemIndex, byte GroupNumber)
{
    if (ItemIndex < 0 || ItemIndex >= WeaponGroups.Length)
        return;

    WeaponGroups[ItemIndex] = GroupNumber;
}

//=============================================================================
// GROUP ARROW INPUT
//=============================================================================

function AtelierMousePressed(
    GUIComponent Sender,
    bool bRepeat)
{
    local int i;
    local int NewGroup;
    local float MouseX;
    local float MouseY;
    local float GroupX;
    local float ArrowWidth;

    if (bRepeat || Controller == None)
        return;

    MouseX = Controller.MouseX;
    MouseY = Controller.MouseY;

    for (i = 0; i < WeaponGroups.Length; i++)
	{
		if (ItemTypes[i] != 0)
			continue;

		if (RowWidth[i] <= 0 || RowHeight[i] <= 0)
            continue;

        if (MouseY < RowY[i]
            || MouseY > RowY[i] + RowHeight[i])
            continue;

        GroupX = RowX[i] + RowWidth[i] * 0.75;
        ArrowWidth = RowWidth[i] * 0.25 / 3.0;

        if (MouseX < GroupX
            || MouseX > GroupX + ArrowWidth * 3.0)
            continue;

        NewGroup = WeaponGroups[i];

        // Left arrow.
        if (MouseX < GroupX + ArrowWidth)
        {
            NewGroup--;

            if (NewGroup < 1)
                NewGroup = 5;
        }
        // Right arrow.
        else if (MouseX > GroupX + ArrowWidth * 2.0)
        {
            NewGroup++;

            if (NewGroup > 5)
                NewGroup = 1;
        }
        else
        {
            return;
        }

        SetIndex(i);

        UpdateWeaponGroup(i, byte(NewGroup));

        OnGroupChanged(i, byte(NewGroup));

        return;
    }
}

//=============================================================================
// ITEM HEIGHT
//=============================================================================

function float AtelierItemHeight(Canvas C)
{
    return (MenuOwner.ActualHeight() / 11) - 1.0;
}

//=============================================================================
// DRAW ITEM
//=============================================================================

function DrawAtelierItem(
    Canvas C,
    int CurIndex,
    float X,
    float Y,
    float Width,
    float Height,
    bool bSelected,
    bool bPending)
{
    local float IconSize;
    local float NameWidth;
    local float GroupWidth;
    local float GroupX;
    local float ArrowWidth;
    local float TextWidth;
    local float TextHeight;

    local string GroupText;

    local texture LeftBG;
    local texture RightBG;

    local bool bLeftHover;
    local bool bRightHover;

    if (CurIndex < 0 || CurIndex >= ItemTypes.Length)
        return;

    // Store the actual drawn row position.
    RowX[CurIndex] = X;
    RowY[CurIndex] = Y;
    RowWidth[CurIndex] = Width;
    RowHeight[CurIndex] = Height;

    //=========================================================
    // SECTION HEADING
    //=========================================================

    if (ItemTypes[CurIndex] == 3)
    {
        C.Style = 1;
        C.SetDrawColor(175, 176, 158, 255);

        C.StrLen(ItemNames[CurIndex], TextWidth, TextHeight);

        C.SetPos(
            X + ItemNameSpacing,
            Y + (Height - TextHeight) / 2);

        C.DrawText(ItemNames[CurIndex]);

        C.SetDrawColor(255, 255, 255, 255);

        return;
    }

    //=========================================================
    // ROW BACKGROUND
    //=========================================================

    IconSize = Height;

    if (ItemTypes[CurIndex] == 0)
    {
        GroupWidth = Width * 0.25;
    }
    else
    {
        GroupWidth = 0;
    }

    NameWidth = Width - IconSize - GroupWidth;

    if (NameWidth < 0)
        return;

    GroupX = X + Width - GroupWidth;
    ArrowWidth = GroupWidth / 3.0;

    if (bSelected)
    {
        LeftBG = SelectedItemBackgroundLeft;
        RightBG = SelectedItemBackgroundRight;
    }
    else
    {
        LeftBG = ItemBackgroundLeft;
        RightBG = ItemBackgroundRight;
    }

    C.Style = 1;
    C.SetDrawColor(255, 255, 255, 255);

    C.SetPos(X, Y);
    C.DrawTileStretched(LeftBG, IconSize, IconSize);

    C.SetPos(X + IconSize, Y + ItemBGYOffset);

    C.DrawTileStretched(
        RightBG,
        NameWidth,
        Height - ItemBGYOffset * 2);

    //=========================================================
    // PERK ICON - WEAPONS ONLY
    //=========================================================

    if (ItemTypes[CurIndex] == 0)
    {
        if (PerkTextures[CurIndex] != None)
        {
            C.SetPos(X + 4, Y + 4);

            C.DrawTile(
                PerkTextures[CurIndex],
                IconSize - 8,
                IconSize - 8,
                0, 0, 256, 256);
        }
    }

    //=========================================================
    // ITEM NAME
    //=========================================================

    if (CurIndex == MouseOverIndex)
        C.SetDrawColor(255, 255, 255, 255);
    else
        C.SetDrawColor(0, 0, 0, 255);

    C.StrLen(
        ItemNames[CurIndex],
        TextWidth,
        TextHeight);

    C.SetPos(
        X + IconSize + ItemNameSpacing,
        Y + (Height - TextHeight) / 2);

    C.DrawText(ItemNames[CurIndex]);

    //=========================================================
    // EQUIPMENT ROWS - NO GROUP CONTROLS
    //=========================================================

    if (ItemTypes[CurIndex] != 0)
    {
        C.SetDrawColor(255, 255, 255, 255);
        return;
    }

    //=========================================================
    // MOUSE HOVER
    //=========================================================

    bLeftHover = false;
    bRightHover = false;

    if (Controller != None)
    {
        if (Controller.MouseY >= Y
            && Controller.MouseY <= Y + Height)
        {
            bLeftHover =
                Controller.MouseX >= GroupX
                && Controller.MouseX < GroupX + ArrowWidth;

            bRightHover =
                Controller.MouseX > GroupX + ArrowWidth * 2.0
                && Controller.MouseX <= GroupX + GroupWidth;
        }
    }

    //=========================================================
    // INVENTORY GROUP BACKGROUND
    //=========================================================

    C.SetDrawColor(255, 255, 255, 255);

    C.SetPos(GroupX, Y + Height * 0.2);

    C.DrawTileStretched(
        GroupBackground,
        GroupWidth,
        Height * 0.6);

    //=========================================================
    // LEFT ARROW
    //=========================================================

    if (bLeftHover)
    {
        C.SetPos(GroupX, Y + Height * 0.2);

        C.DrawTileStretched(
            ArrowHighlight,
            ArrowWidth,
            Height * 0.6);
    }

    C.SetDrawColor(175, 176, 158, 255);

    if (bLeftHover)
        C.SetDrawColor(255, 255, 255, 255);

    C.StrLen("<", TextWidth, TextHeight);

    C.SetPos(
        GroupX + (ArrowWidth - TextWidth) / 2,
        Y + (Height - TextHeight) / 2);

    C.DrawText("<");

    //=========================================================
    // GROUP NUMBER
    //=========================================================

    GroupText = string(WeaponGroups[CurIndex]);

    C.SetDrawColor(175, 176, 158, 255);

    C.StrLen(GroupText, TextWidth, TextHeight);

    C.SetPos(
        GroupX + ArrowWidth
        + (ArrowWidth - TextWidth) / 2,
        Y + (Height - TextHeight) / 2);

    C.DrawText(GroupText);

    //=========================================================
    // RIGHT ARROW
    //=========================================================

    if (bRightHover)
    {
        C.SetDrawColor(255, 255, 255, 255);

        C.SetPos(
            GroupX + ArrowWidth * 2.0,
            Y + Height * 0.2);

        C.DrawTileStretched(
            ArrowHighlight,
            ArrowWidth,
            Height * 0.6);
    }

    C.SetDrawColor(175, 176, 158, 255);

    if (bRightHover)
        C.SetDrawColor(255, 255, 255, 255);

    C.StrLen(">", TextWidth, TextHeight);

    C.SetPos(
        GroupX + ArrowWidth * 2.0
        + (ArrowWidth - TextWidth) / 2,
        Y + (Height - TextHeight) / 2);

    C.DrawText(">");

    C.SetDrawColor(255, 255, 255, 255);
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    StyleName="ItemBoxInfo"
    FontScale=FNS_Medium
    TextAlign=TXTA_Left
    bSorted=False
    bInitializeList=False

    ItemNameSpacing=10.0
    ItemBGYOffset=6.0

    MouseOverIndex=-1
    MouseOverXIndex=-1

    ItemBackgroundLeft=Texture'KF_InterfaceArt_tex.Menu.Item_box_box'
    ItemBackgroundRight=Texture'KF_InterfaceArt_tex.Menu.Item_box_bar'

    SelectedItemBackgroundLeft=Texture'KF_InterfaceArt_tex.Menu.Item_box_box_Highlighted'
    SelectedItemBackgroundRight=Texture'KF_InterfaceArt_tex.Menu.Item_box_bar_Highlighted'

    GroupBackground=Texture'KF_InterfaceArt_tex.Menu.Innerborder_transparent'

    ArrowBackground=Texture'KF_InterfaceArt_tex.Menu.Button'
    ArrowHighlight=Texture'KF_InterfaceArt_tex.Menu.button_Highlight'

    GetItemHeight=BW_AtelierWeaponList.AtelierItemHeight
}