class BW_KFTab_Atelier extends UT2K4TabPanel;

//=============================================================================
// ATELIER - WEAPON SELECTION
//=============================================================================

var array< class<BallisticWeapon> > AtelierWeapons;

var class<BallisticWeapon> SelectedWeapon;
var int SelectedWeaponIndex;

var bool bUpdatingWeaponList;

// GUI row index -> AtelierWeapons index.
// -1 means the row is equipment, a grenade or a heading.
var array<int> AtelierRowWeaponIndices;


//=============================================================================
// ATELIER - INVENTORY GROUPS
//=============================================================================

struct AtelierGroupEntry
{
    var class<BallisticWeapon> WeaponClass;
    var byte InventoryGroup;
};

var array<AtelierGroupEntry> AtelierGroupOverrides;


//=============================================================================
// 3D WEAPON PREVIEW
//=============================================================================

var automated GUIImage PreviewBackground;

var KFSpinnyWeap PreviewActor;

var rotator PreviewRotation;
var float PreviewYaw;
var float PreviewSpinSpeed;
var float LastPreviewTime;
var float PreviewDistance;

var rotator PreviewHomeRotation;

var float PreviewHomeDistance;
var float PreviewPanX;
var float PreviewPanY;

var float LastPreviewInteractionTime;

var bool bPreviewMiddleDown;
var bool bPreviewShiftDown;
var bool bPreviewManualControl;

var float PreviewRotateSensitivity;
var float PreviewPanSensitivity;
var float PreviewZoomStep;

var bool bPreviewResetting;
var float PreviewResetStartTime;

var rotator PreviewResetStartRotation;

var float PreviewResetStartDistance;
var float PreviewResetStartPanX;
var float PreviewResetStartPanY;

var float PreviewLastMouseX;
var float PreviewLastMouseY;
var bool bPreviewMousePositionValid;
var float PreviewSavedYaw;

var int SelectedCamoIndex;
var bool bUpdatingCamoList;
var int PreviewCamoIndex;
var bool bRandomCamoSelected;


//=============================================================================
// GUI COMPONENTS
//=============================================================================

var automated GUIListBox WeaponList;
var automated GUILabel WeaponNameLabel;
var automated GUILabel WeaponDescriptionLabel;
var automated GUILabel WeaponListLabel;
var automated GUIImage WeaponListBackground;
var automated GUIImage PreviewFrame;
var automated GUIImage WeaponDescriptionBackground;
var automated GUIImage AtelierDescriptionBackground;
var automated GUIScrollTextBox AtelierDescriptionText;
var automated GUIComboBox CamoSelectionCombo;
var automated GUILabel CamoSelectionLabel;
var automated GUIButton CamoPaintButton;


//=============================================================================
// INITIALISATION
//=============================================================================

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    Super.InitComponent(MyController, MyOwner);

    OnKeyEvent = PreviewKeyEvent;

    if (WeaponList != None)
        WeaponList.OnChange = WeaponListChanged;
		
	if (CamoPaintButton != None)
		CamoPaintButton.OnClick = PaintSelectedCamo;
		
	if (CamoSelectionCombo != None)
        CamoSelectionCombo.OnChange = CamoSelectionChanged;

    if (PreviewBackground != None)
    {
        PreviewBackground.OnRendered = DrawWeaponPreview;
        PreviewBackground.OnKeyEvent = PreviewKeyEvent;
        PreviewBackground.OnMousePressed = PreviewMousePressed;

        PreviewBackground.bAcceptsInput = true;
        PreviewBackground.bCaptureMouse = true;
        PreviewBackground.bTabStop = true;
        PreviewBackground.bNeverFocus = false;
    }
}

function PreviewMousePressed(GUIComponent Sender, bool bRepeat)
{
    PreviewBackground.SetFocus(PreviewBackground);
}

function PreviewMouseReleased(GUIComponent Sender)
{
    bPreviewMiddleDown = false;

    if (bPreviewManualControl)
        RegisterPreviewInteraction();
}

function ShowPanel(bool bShow)
{
    Super.ShowPanel(bShow);

    if (bShow)
    {
        RebuildWeaponList();
        PopulateWeaponList();
        SelectWeapon(0);

        if (AtelierDescriptionText != None)
        {
            AtelierDescriptionText.SetContent(
                "Welcome to my Atelier, survivor! In a world torn apart by the Zed outbreak, your weapon is more than just a means of survival, it's your lifeline. Make it your own with custom paintjobs, inspect every detail of its craftsmanship, study its statistics, and upgrade its performance to give you the edge when the Zeds come knocking. Fine-tune your loadout preferences and inventory groups to suit your fighting style, and uncover the details, history and stories behind the weapons in your collection. Every weapon has a story, every survivor has a style, and every little advantage could be the difference between making it through another night... or becoming part of the horde."
            );
        }

        if (WeaponList != None
            && WeaponListBackground != None
            && Controller != None)
        {
            WeaponList.SetPosition(
                WeaponListBackground.WinLeft
                    + 7.0 / float(Controller.ResX),

                WeaponListBackground.WinTop
                    + 55.0 / float(Controller.ResY),

                WeaponListBackground.WinWidth
                    - 15.0 / float(Controller.ResX),

                WeaponListBackground.WinHeight
                    - 45.0 / float(Controller.ResY),

                true
            );
        }
    }
    else
    {
        if (PreviewActor != None)
            PreviewActor.bHidden = true;
    }
}


//=============================================================================
// PREVIEW INPUT
//=============================================================================

function bool PreviewKeyEvent(
    out byte Key,
    out byte State,
    float Delta)
{
    if (Controller == None || PreviewBackground == None)
        return false;

    //=============================================================
    // MIDDLE MOUSE RELEASE
    // Always process release, even when mouse is outside preview.
    //=============================================================

    if (Key == 4 && State == 3)
    {
        bPreviewMiddleDown = false;
        bPreviewMousePositionValid = false;

        LastPreviewInteractionTime =
            PlayerOwner().Level.TimeSeconds;

        return true;
    }

    //=============================================================
    // CHECK MOUSE POSITION
    //=============================================================

    if (Controller.MouseX < PreviewBackground.ActualLeft()
        || Controller.MouseX > PreviewBackground.ActualLeft()
            + PreviewBackground.ActualWidth()
        || Controller.MouseY < PreviewBackground.ActualTop()
        || Controller.MouseY > PreviewBackground.ActualTop()
            + PreviewBackground.ActualHeight())
        return false;

    //=============================================================
    // MIDDLE MOUSE PRESS
    //=============================================================

    if (Key == 4 && State == 1)
    {
        bPreviewMiddleDown = true;
        bPreviewMousePositionValid = false;
        bPreviewManualControl = true;

        LastPreviewInteractionTime =
            PlayerOwner().Level.TimeSeconds;

        return true;
    }

    //=============================================================
    // MOUSE WHEEL UP
    //=============================================================

    if (Key == 236 && State == 1)
    {
        PreviewDistance -= PreviewZoomStep;
        PreviewDistance = FMax(20, PreviewDistance);

        RegisterPreviewInteraction();
        return true;
    }

    //=============================================================
    // MOUSE WHEEL DOWN
    //=============================================================

    if (Key == 237 && State == 1)
    {
        PreviewDistance += PreviewZoomStep;
        PreviewDistance = FMin(100, PreviewDistance);

        RegisterPreviewInteraction();
        return true;
    }

    return false;
}

function bool PreviewMouseMove(float DeltaX, float DeltaY)
{
    if (Controller == None)
        return false;

    if (Controller.KeyDown[4] == 0)
        return false;

    bPreviewMiddleDown = true;

    if (Controller.ShiftPressed)
    {
        PreviewPanX = FClamp(
            PreviewPanX + DeltaX * PreviewPanSensitivity,
            -60,
            60
        );

        PreviewPanY = FClamp(
            PreviewPanY - DeltaY * PreviewPanSensitivity,
            -60,
            60
        );
    }
    else
    {
        PreviewRotation.Yaw -=
            int(DeltaX * PreviewRotateSensitivity);

        PreviewRotation.Roll -=
            int(DeltaY * PreviewRotateSensitivity);
    }

    RegisterPreviewInteraction();

    return true;
}

function RegisterPreviewInteraction()
{
    bPreviewManualControl = true;
    bPreviewResetting = false;

    LastPreviewInteractionTime =
        PlayerOwner().Level.TimeSeconds;
}


//=============================================================================
// BUILD WEAPON LIST
//=============================================================================

function bool IsAtelierEquipment(class<BallisticWeapon> WeaponClass)
{
    if (WeaponClass == None)
        return false;

    // Stim
    if (WeaponClass == class'BW_WD000_KF.Tool_ICIS25_Main')
        return true;

    // Welder
    if (WeaponClass == class'BW_WD000_KF.Tool_WD200_Main')
        return true;

    // Grenades
    if (class<BallisticHandGrenade>(WeaponClass) != None)
        return true;

    return false;
}

function RebuildWeaponList()
{
    local Inventory Inv;
    local BallisticWeapon BW;
    local class<BallisticWeapon> WeaponClass;

    AtelierWeapons.Remove(0, AtelierWeapons.Length);

    SelectedWeapon = None;
    SelectedWeaponIndex = -1;

    if (PlayerOwner() == None || PlayerOwner().Pawn == None)
        return;

    for (Inv = PlayerOwner().Pawn.Inventory;
         Inv != None;
         Inv = Inv.Inventory)
    {
        BW = BallisticWeapon(Inv);

        if (BW == None)
            continue;

        WeaponClass = BW.Class;

        if (WeaponClass == None)
            continue;

        if (!WeaponClass.default.bHasAtelier)
            continue;

        if (FindAtelierWeapon(WeaponClass) != -1)
            continue;

        AtelierWeapons[AtelierWeapons.Length] = WeaponClass;
    }
}


//=============================================================================
// POPULATE GUI LIST
//=============================================================================

function PopulateWeaponList()
{
    local int i;
    local BW_AtelierWeaponList AtelierList;
    local bool bEquipmentHeadingAdded;

    if (WeaponList == None || WeaponList.List == None)
        return;

    AtelierList = BW_AtelierWeaponList(WeaponList.List);

    if (AtelierList == None)
        return;

    bUpdatingWeaponList = true;

    AtelierList.ClearAtelierItems();

    AtelierRowWeaponIndices.Remove(
        0,
        AtelierRowWeaponIndices.Length);

    AtelierList.OnGroupChanged = AtelierGroupChanged;

    //=========================================================
    // WEAPONS
    //=========================================================

    for (i = 0; i < AtelierWeapons.Length; i++)
    {
        if (AtelierWeapons[i] == None)
            continue;

        if (IsAtelierEquipment(AtelierWeapons[i]))
            continue;

        if (AtelierRowWeaponIndices.Length == 0)
        {
            AtelierList.AddAtelierSection("WEAPONS");

            AtelierRowWeaponIndices[
                AtelierRowWeaponIndices.Length] = -1;
        }

        AtelierList.AddAtelierItem(
            AtelierWeapons[i],
            GetWeaponGroup(AtelierWeapons[i]));

        AtelierRowWeaponIndices[
            AtelierRowWeaponIndices.Length] = i;
    }

    //=========================================================
    // EQUIPMENT
    //=========================================================

    for (i = 0; i < AtelierWeapons.Length; i++)
    {
        if (AtelierWeapons[i] == None)
            continue;

        if (!IsAtelierEquipment(AtelierWeapons[i]))
            continue;

        if (!bEquipmentHeadingAdded)
        {
            AtelierList.AddAtelierSection("EQUIPMENT");

            AtelierRowWeaponIndices[
                AtelierRowWeaponIndices.Length] = -1;

            bEquipmentHeadingAdded = true;
        }

        AtelierList.AddAtelierItem(
            AtelierWeapons[i],
            GetWeaponGroup(AtelierWeapons[i]));

        AtelierRowWeaponIndices[
            AtelierRowWeaponIndices.Length] = i;
    }

    bUpdatingWeaponList = false;
}


//=============================================================================
// ATELIER - GROUP ARROW CHANGED
//=============================================================================

function AtelierGroupChanged(int ItemIndex, byte NewGroup)
{
    local int WeaponIndex;

    if (ItemIndex < 0
        || ItemIndex >= AtelierRowWeaponIndices.Length)
        return;

    WeaponIndex = AtelierRowWeaponIndices[ItemIndex];

    if (WeaponIndex < 0
        || WeaponIndex >= AtelierWeapons.Length)
        return;

    if (AtelierWeapons[WeaponIndex] == None)
        return;

    SelectWeapon(WeaponIndex);

    SetWeaponGroup(
        AtelierWeapons[WeaponIndex],
        NewGroup);
}


//=============================================================================
// CREATE PREVIEW ACTOR
//=============================================================================

function CreatePreviewActor()
{
    if (PreviewActor != None)
        return;

    if (PlayerOwner() == None)
        return;

    PreviewActor = PlayerOwner().Spawn(class'KFGui.KFSpinnyWeap');

    if (PreviewActor == None)
        return;

    PreviewActor.bHidden = true;
    PreviewActor.bPlayRandomAnims = false;
    PreviewActor.bPlayCrouches = false;
    PreviewActor.SpinRate = 0;

    PreviewYaw = 0;
    LastPreviewTime = 0;
}


//=============================================================================
// ATELIER - POPULATE CAMO LIST
//=============================================================================

function PopulateCamoList()
{
    local BallisticWeapon OwnedWeapon;
    local BW_KFPlayerController BWPC;
    local class<BW_Camo> CamoClass;
    local byte CamoIndex;
    local byte RandomMode;
    local int i;

    if (CamoSelectionCombo == None)
        return;

    bUpdatingCamoList = true;

    OwnedWeapon = GetOwnedAtelierWeapon();

    //=============================================================
    // CHECK CAMO AVAILABILITY
    //=============================================================

    if (!AreCamoMaterialsAvailable(OwnedWeapon))
    {
        CamoSelectionCombo.Clear();
        CamoSelectionCombo.AddItem("Camos Unavailable");

        CamoSelectionCombo.SetIndex(0);
        CamoSelectionCombo.SetText("Camos Unavailable");

        CamoSelectionCombo.DisableMe();

        PreviewCamoIndex = 0;
        SelectedCamoIndex = 0;
        bRandomCamoSelected = false;

        bUpdatingCamoList = false;
        return;
    }

    // Camos are available.
    CamoSelectionCombo.EnableMe();

    //=============================================================
    // POPULATE CAMO LIST
    //=============================================================

    CamoSelectionCombo.Clear();

    CamoSelectionCombo.AddItem("Random");

    BWPC = BW_KFPlayerController(PlayerOwner());

    if (OwnedWeapon != None && OwnedWeapon.bHasCamos)
    {
        for (i = 0; i < OwnedWeapon.CamoClasses.Length; i++)
        {
            CamoClass = class<BW_Camo>(OwnedWeapon.CamoClasses[i]);

            if (CamoClass == None)
            {
                if (i == 0)
                    CamoSelectionCombo.AddItem("Default");
                else
                    CamoSelectionCombo.AddItem("Unavailable");

                continue;
            }

            CamoSelectionCombo.AddItem(CamoClass.default.CamoName);
        }

        // Preview reflects the currently applied camo.
        PreviewCamoIndex = OwnedWeapon.CurrentCamo;

        if (PreviewCamoIndex >= OwnedWeapon.CamoClasses.Length)
            PreviewCamoIndex = 0;

        SelectedCamoIndex = PreviewCamoIndex + 1;
        bRandomCamoSelected = false;

        // Restore saved purchase preference.
        if (BWPC != None
            && BWPC.GetGlobalWeaponCamoPreference(
                string(SelectedWeapon.Name),
                CamoIndex,
                RandomMode))
        {
            if (RandomMode != 0)
            {
                bRandomCamoSelected = true;
                SelectedCamoIndex = 0;
            }
            else if (CamoIndex < OwnedWeapon.CamoClasses.Length)
            {
                SelectedCamoIndex = CamoIndex + 1;
            }
        }
    }
    else
    {
        CamoSelectionCombo.AddItem("Default");

        PreviewCamoIndex = 0;
        SelectedCamoIndex = 1;
        bRandomCamoSelected = false;
    }

    //=============================================================
    // SET DROPDOWN SELECTION
    //=============================================================

    if (SelectedCamoIndex < CamoSelectionCombo.ItemCount())
    {
        CamoSelectionCombo.SetIndex(SelectedCamoIndex);

        CamoSelectionCombo.SetText(
            CamoSelectionCombo.GetItem(SelectedCamoIndex));
    }
    else
    {
        SelectedCamoIndex = 1;
        PreviewCamoIndex = 0;
        bRandomCamoSelected = false;

        CamoSelectionCombo.SetIndex(SelectedCamoIndex);

        CamoSelectionCombo.SetText(
            CamoSelectionCombo.GetItem(SelectedCamoIndex));
    }

    bUpdatingCamoList = false;
}

function bool PaintSelectedCamo(GUIComponent Sender)
{
    local BallisticWeapon OwnedWeapon;
    local BW_KFPlayerController BWPC;
    local byte CamoIndex;
    local byte RandomMode;

    OwnedWeapon = GetOwnedAtelierWeapon();

    if (OwnedWeapon == None)
        return true;

    BWPC = BW_KFPlayerController(PlayerOwner());

    if (BWPC == None)
        return true;

    RandomMode = byte(bRandomCamoSelected);

    if (bRandomCamoSelected)
    {
        CamoIndex = 0;
    }
    else
    {
        if (SelectedCamoIndex <= 0)
            return true;

        CamoIndex = byte(SelectedCamoIndex - 1);
    }

    // Save the persistent client preference.
    BWPC.SetGlobalWeaponCamoPreference(string(SelectedWeapon.Name), CamoIndex, bRandomCamoSelected);

    // Update the server's temporary preference.
    BWPC.ServerSetWeaponCamoPreference(string(SelectedWeapon.Name), CamoIndex, RandomMode);

    // Random is a purchase preference only; do not repaint the current weapon.
    if (bRandomCamoSelected)
        return true;

    // Apply the selected camo to the currently owned weapon.
    OwnedWeapon.ServerSetCamo(CamoIndex, false);

    return true;
}

function bool AreCamoMaterialsAvailable(BallisticWeapon OwnedWeapon)
{
    local class<BW_Camo> CamoClass;
    local Material CamoMaterial;
    local int i, j;
    local int MaterialCount;

    if (OwnedWeapon == None || !OwnedWeapon.bHasCamos)
        return false;

    for (i = 0; i < OwnedWeapon.CamoClasses.Length; i++)
    {
        CamoClass = class<BW_Camo>(OwnedWeapon.CamoClasses[i]);

        if (CamoClass == None)
            continue;

        for (j = 0; j < CamoClass.default.AtelierMaterials.Length; j++)
        {
            MaterialCount++;

            CamoMaterial = Material(DynamicLoadObject(
                CamoClass.default.AtelierMaterials[j].MaterialReference,
                class'Material',
                true
            ));

            if (CamoMaterial == None)
            {
                log("BW CAMO ERROR: Failed to load Atelier material!");
                log("Weapon: "$OwnedWeapon.Class);
                log("Camo: "$CamoClass);
                log("Material Index: "$CamoClass.default.AtelierMaterials[j].MaterialIndex);
                log("Material Reference: "$CamoClass.default.AtelierMaterials[j].MaterialReference);

                return false;
            }
        }
    }

    return MaterialCount > 0;
}


//=============================================================================
// UPDATE PREVIEW MESH
//=============================================================================

function UpdatePreviewMesh()
{
    local class<BallisticPickup> AtelierPickupClass;
	local BallisticWeapon OwnedWeapon;
	local class<BW_Camo> CamoClass;
	local int i;

    if (SelectedWeapon == None)
    {
        if (PreviewActor != None)
            PreviewActor.bHidden = true;

        return;
    }

    CreatePreviewActor();

    if (PreviewActor == None)
        return;

    PreviewActor.bHidden = true;

    //=============================================================
    // GET PICKUP CLASS
    //=============================================================

    AtelierPickupClass =
        class<BallisticPickup>(
            SelectedWeapon.default.PickupClass);

    if (AtelierPickupClass == None)
        return;

    if (AtelierPickupClass.default.AtelierMesh == None)
        return;

    //=============================================================
    // APPLY ATELIER PICKUP MESH
    //=============================================================

    PreviewActor.LinkMesh(None);

    for (i = 0; i < PreviewActor.Skins.Length; i++)
		PreviewActor.Skins[i] = None;

    PreviewActor.SetDrawType(DT_StaticMesh);

    PreviewActor.SetStaticMesh(
        AtelierPickupClass.default.AtelierMesh);

    PreviewActor.SetDrawScale(
        AtelierPickupClass.default.AtelierMeshScale);

    PreviewActor.SetDrawScale3D(vect(1,1,1));
	
	//=============================================================
    // APPLY PREVIEW CAMO
    //=============================================================

    OwnedWeapon = GetOwnedAtelierWeapon();

    if (OwnedWeapon != None)
    {
        if (PreviewCamoIndex >= 0
            && PreviewCamoIndex < OwnedWeapon.CamoClasses.Length)
        {
            CamoClass = class<BW_Camo>(OwnedWeapon.CamoClasses[PreviewCamoIndex]);

            ApplyAtelierCamoMaterials(CamoClass);
        }
    }
	
    //=============================================================
    // RESET PREVIEW ORIENTATION
    //=============================================================

    PreviewRotation = PlayerOwner().Rotation;
    PreviewRotation.Pitch = 0;
    PreviewRotation.Roll = 0;
    PreviewRotation.Yaw = 0;

    PreviewHomeRotation = PreviewRotation;
    PreviewHomeDistance = PreviewDistance;

    PreviewYaw = 0;
    PreviewPanX = 0;
    PreviewPanY = 0;

    //=============================================================
    // RESET INTERACTION STATE
    //=============================================================

    bPreviewMiddleDown = false;
    bPreviewShiftDown = false;
    bPreviewManualControl = false;

    bPreviewMousePositionValid = false;
    PreviewLastMouseX = 0;
    PreviewLastMouseY = 0;

    bPreviewResetting = false;
    PreviewResetStartTime = 0;

    LastPreviewTime = 0;

    LastPreviewInteractionTime =
        PlayerOwner().Level.TimeSeconds;

    PreviewActor.SetRotation(PreviewRotation);

    PreviewActor.bHidden = false;
}


//=============================================================================
// DRAW WEAPON PREVIEW
//=============================================================================

function DrawWeaponPreview(Canvas C)
{
    local vector CamPos, X, Y, Z;
    local rotator CamRot, R;

    local float DeltaTime;
    local float CurrentTime;
    local float ResetAlpha;
    local float DeltaX, DeltaY;

    local int ResetPitchDelta;
    local int ResetYawDelta;
    local int ResetRollDelta;

    if (PreviewActor == None
        || PreviewBackground == None
        || SelectedWeapon == None)
        return;

    if (PreviewActor.bHidden)
        return;

    CurrentTime = PlayerOwner().Level.TimeSeconds;

    C.GetCameraLocation(CamPos, CamRot);
    GetAxes(CamRot, X, Y, Z);

    //=============================================================
    // MIDDLE MOUSE DRAG
    //=============================================================

    if (Controller != None && Controller.KeyDown[4] != 0)
    {
        if (!bPreviewMiddleDown
            || !bPreviewMousePositionValid)
        {
            bPreviewMiddleDown = true;

            PreviewLastMouseX = Controller.MouseX;
            PreviewLastMouseY = Controller.MouseY;

            bPreviewMousePositionValid = true;

            RegisterPreviewInteraction();
        }
        else
        {
            DeltaX = Controller.MouseX - PreviewLastMouseX;
            DeltaY = Controller.MouseY - PreviewLastMouseY;

            PreviewLastMouseX = Controller.MouseX;
            PreviewLastMouseY = Controller.MouseY;

            if (Abs(DeltaX) > 0.00001
                || Abs(DeltaY) > 0.00001)
            {
                if (Controller.ShiftPressed)
                {
                    PreviewPanX = FClamp(
                        PreviewPanX
                        + DeltaX * PreviewPanSensitivity,
                        -60,
                        60
                    );

                    PreviewPanY = FClamp(
                        PreviewPanY
                        - DeltaY * PreviewPanSensitivity,
                        -60,
                        60
                    );
                }
                else
                {
                    PreviewRotation.Yaw -=
                        int(DeltaX * PreviewRotateSensitivity);

                    PreviewRotation.Roll -=
                        int(DeltaY * PreviewRotateSensitivity);
                }

                RegisterPreviewInteraction();
            }
        }
    }
    else if (bPreviewMiddleDown)
    {
        // Detect release even if the mouse is outside the preview.
        bPreviewMiddleDown = false;
        bPreviewMousePositionValid = false;

        RegisterPreviewInteraction();
    }

    //=============================================================
    // BEGIN AUTOMATIC RESET AFTER FIVE SECONDS
    //=============================================================

    if (bPreviewManualControl
        && !bPreviewMiddleDown
        && !bPreviewResetting
        && CurrentTime - LastPreviewInteractionTime >= 5.0)
    {
        bPreviewResetting = true;
        PreviewResetStartTime = CurrentTime;

        PreviewSavedYaw = PreviewYaw;

        PreviewResetStartRotation = PreviewRotation;

        PreviewResetStartDistance = PreviewDistance;
        PreviewResetStartPanX = PreviewPanX;
        PreviewResetStartPanY = PreviewPanY;
    }

    //=============================================================
    // SMOOTH RESET OVER ONE SECOND
    //=============================================================

    if (bPreviewResetting)
    {
        ResetAlpha = FClamp(
            (CurrentTime - PreviewResetStartTime) / 1.0,
            0.0,
            1.0
        );

        ResetPitchDelta =
            PreviewHomeRotation.Pitch
            - PreviewResetStartRotation.Pitch;

        ResetYawDelta =
            PreviewHomeRotation.Yaw
            - PreviewResetStartRotation.Yaw;

        ResetRollDelta =
            PreviewHomeRotation.Roll
            - PreviewResetStartRotation.Roll;

        while (ResetPitchDelta > 32768)
            ResetPitchDelta -= 65536;

        while (ResetPitchDelta < -32768)
            ResetPitchDelta += 65536;

        while (ResetYawDelta > 32768)
            ResetYawDelta -= 65536;

        while (ResetYawDelta < -32768)
            ResetYawDelta += 65536;

        while (ResetRollDelta > 32768)
            ResetRollDelta -= 65536;

        while (ResetRollDelta < -32768)
            ResetRollDelta += 65536;

        PreviewRotation.Pitch =
            PreviewResetStartRotation.Pitch
            + int(ResetPitchDelta * ResetAlpha);

        PreviewRotation.Yaw =
            PreviewResetStartRotation.Yaw
            + int(ResetYawDelta * ResetAlpha);

        PreviewRotation.Roll =
            PreviewResetStartRotation.Roll
            + int(ResetRollDelta * ResetAlpha);

        PreviewDistance =
            PreviewResetStartDistance
            + (PreviewHomeDistance - PreviewResetStartDistance)
            * ResetAlpha;

        PreviewPanX =
            PreviewResetStartPanX * (1.0 - ResetAlpha);

        PreviewPanY =
            PreviewResetStartPanY * (1.0 - ResetAlpha);

        if (ResetAlpha >= 1.0)
        {
            PreviewRotation = PreviewHomeRotation;
            PreviewDistance = PreviewHomeDistance;

            PreviewPanX = 0;
            PreviewPanY = 0;

            PreviewYaw = PreviewSavedYaw;

            bPreviewResetting = false;
            bPreviewManualControl = false;

            LastPreviewTime = CurrentTime;
        }
    }

    //=============================================================
    // AUTOMATIC ROTATION
    //=============================================================

    if (!bPreviewManualControl && !bPreviewResetting)
    {
        if (LastPreviewTime > 0)
        {
            DeltaTime = FMin(
                CurrentTime - LastPreviewTime,
                0.1);

            PreviewYaw += PreviewSpinSpeed * DeltaTime;
        }
    }

    LastPreviewTime = CurrentTime;

    R = PreviewRotation;
    R.Yaw += int(PreviewYaw);

    PreviewActor.SetRotation(R);

    //=============================================================
    // POSITION PREVIEW
    //=============================================================

    PreviewActor.SetLocation(
        CamPos
        + X * PreviewDistance
        + Y * PreviewPanX
        + Z * PreviewPanY
    );

    //=============================================================
    // DRAW PREVIEW
    //=============================================================

    C.DrawActorClipped(
        PreviewActor,
        false,
        PreviewBackground.ActualLeft(),
        PreviewBackground.ActualTop(),
        PreviewBackground.ActualWidth(),
        PreviewBackground.ActualHeight(),
        true,
        65.0);
}


//=============================================================================
// ATELIER - INVENTORY GROUPS
//=============================================================================

function int FindGroupOverride(class<BallisticWeapon> WeaponClass)
{
    local int i;

    for (i = 0; i < AtelierGroupOverrides.Length; i++)
    {
        if (AtelierGroupOverrides[i].WeaponClass == WeaponClass)
            return i;
    }

    return -1;
}

function byte GetWeaponGroup(class<BallisticWeapon> WeaponClass)
{
    local BW_KFPlayerController BWPC;
    local Inventory Inv;
    local BallisticWeapon BW;
    local byte SavedGroup;

    if (WeaponClass == None)
        return 1;

    BWPC = BW_KFPlayerController(PlayerOwner());

    // Session - Last Saved.
    if (!IsAtelierEquipment(WeaponClass) && BWPC != None)
    {
        if (BWPC.SlotMemoryMode == 1)
        {
            if (BWPC.GetSessionSlotMemory(
                string(WeaponClass.Name),
                SavedGroup))
                return Clamp(SavedGroup, 1, 5);
        }

        // Global - Last Saved.
        else if (BWPC.SlotMemoryMode == 2)
        {
            if (BWPC.GetGlobalSlotMemory(
                string(WeaponClass.Name),
                SavedGroup))
                return Clamp(SavedGroup, 1, 5);
        }
    }

    // Read the actual group from the currently owned weapon.
    if (PlayerOwner() != None && PlayerOwner().Pawn != None)
    {
        for (Inv = PlayerOwner().Pawn.Inventory;
             Inv != None;
             Inv = Inv.Inventory)
        {
            BW = BallisticWeapon(Inv);

            if (BW != None && BW.Class == WeaponClass)
                return Clamp(BW.InventoryGroup, 1, 5);
        }
    }

    // No owned instance or saved assignment.
    return Clamp(WeaponClass.default.InventoryGroup, 1, 5);
}

function SetWeaponGroup(
    class<BallisticWeapon> WeaponClass,
    byte NewGroup)
{
    local int i;
    local int ListIndex;
    local Inventory Inv;
    local BallisticWeapon BW;
    local BW_AtelierWeaponList AtelierList;
    local BW_KFPlayerController BWPC;

    if (WeaponClass == None)
        return;

    NewGroup = Clamp(NewGroup, 1, 5);

    BWPC = BW_KFPlayerController(PlayerOwner());

    // Update the Atelier's temporary working list.
    i = FindGroupOverride(WeaponClass);

    if (i == -1)
    {
        i = AtelierGroupOverrides.Length;

        AtelierGroupOverrides.Length = i + 1;
        AtelierGroupOverrides[i].WeaponClass = WeaponClass;
    }

    AtelierGroupOverrides[i].InventoryGroup = NewGroup;

    // Save according to the selected memory mode.
    if (BWPC != None)
    {
        if (BWPC.SlotMemoryMode == 1)
        {
            BWPC.SetSessionSlotMemory(
                string(WeaponClass.Name),
                NewGroup);

            BWPC.ServerSetSlotMemory(
                string(WeaponClass.Name),
                NewGroup);
        }
        else if (BWPC.SlotMemoryMode == 2)
        {
            BWPC.SetGlobalSlotMemory(
                string(WeaponClass.Name),
                NewGroup);

            BWPC.ServerSetSlotMemory(
                string(WeaponClass.Name),
                NewGroup);
        }
    }

    // Update the displayed inventory group.
    if (WeaponList != None && WeaponList.List != None)
    {
        AtelierList = BW_AtelierWeaponList(WeaponList.List);

        if (AtelierList != None)
        {
            for (ListIndex = 0;
                 ListIndex < AtelierRowWeaponIndices.Length;
                 ListIndex++)
            {
                if (AtelierRowWeaponIndices[ListIndex] != -1
                    && AtelierWeapons[
                        AtelierRowWeaponIndices[ListIndex]] == WeaponClass)
                {
                    AtelierList.UpdateWeaponGroup(ListIndex, NewGroup);
                    break;
                }
            }
        }
    }

    // Apply the group to the currently owned weapon.
    if (PlayerOwner() == None || PlayerOwner().Pawn == None)
        return;

    for (Inv = PlayerOwner().Pawn.Inventory;
         Inv != None;
         Inv = Inv.Inventory)
    {
        BW = BallisticWeapon(Inv);

        if (BW != None && BW.Class == WeaponClass)
            BW.InventoryGroup = NewGroup;
    }
}

function PreviousWeaponGroup()
{
    local int NewGroup;

    if (SelectedWeapon == None)
        return;

    NewGroup = GetWeaponGroup(SelectedWeapon) - 1;

    if (NewGroup < 1)
        NewGroup = 5;
    else if (NewGroup > 5)
        NewGroup = 1;

    SetWeaponGroup(SelectedWeapon, NewGroup);
}

function NextWeaponGroup()
{
    local int NewGroup;

    if (SelectedWeapon == None)
        return;

    NewGroup = GetWeaponGroup(SelectedWeapon) + 1;

    if (NewGroup < 1)
        NewGroup = 5;
    else if (NewGroup > 5)
        NewGroup = 1;

    SetWeaponGroup(SelectedWeapon, NewGroup);
}


//=============================================================================
// FIND WEAPON
//=============================================================================

function int FindAtelierWeapon(class<BallisticWeapon> WeaponClass)
{
    local int i;

    for (i = 0; i < AtelierWeapons.Length; i++)
    {
        if (AtelierWeapons[i] == WeaponClass)
            return i;
    }

    return -1;
}

function PopulateCamoSelection()
{
    local int i;
    local BallisticWeapon OwnedWeapon;
    local class<BW_Camo> CamoClass;

    if (CamoSelectionCombo == None)
        return;

    bUpdatingCamoList = true;

    CamoSelectionCombo.List.Clear();

    OwnedWeapon = GetOwnedAtelierWeapon();

    SelectedCamoIndex = 0;

    if (OwnedWeapon != None && OwnedWeapon.bHasCamos)
    {
        for (i = 0; i < OwnedWeapon.CamoClasses.Length; i++)
        {
            CamoClass = class<BW_Camo>(OwnedWeapon.CamoClasses[i]);

            if (CamoClass == None)
                continue;

            CamoSelectionCombo.List.Add(CamoClass.default.CamoName);
        }

        SelectedCamoIndex = OwnedWeapon.CurrentCamo;
    }

    if (SelectedCamoIndex >= 0
        && SelectedCamoIndex < CamoSelectionCombo.List.ItemCount)
        CamoSelectionCombo.List.SetIndex(SelectedCamoIndex);
    else
        SelectedCamoIndex = 0;

    bUpdatingCamoList = false;
}

function CamoSelectionChanged(GUIComponent Sender)
{
    local BallisticWeapon OwnedWeapon;

    if (bUpdatingCamoList || CamoSelectionCombo == None)
        return;

    SelectedCamoIndex = CamoSelectionCombo.GetIndex();

    OwnedWeapon = GetOwnedAtelierWeapon();

    if (SelectedCamoIndex == 0)
    {
        // Random has no actual camo index.
        // Preview the currently applied camo until Paint is pressed.
        bRandomCamoSelected = true;

        PreviewCamoIndex = 0;

        if (OwnedWeapon != None)
            PreviewCamoIndex = OwnedWeapon.CurrentCamo;
    }
    else
    {
        bRandomCamoSelected = false;

        // Remove the Random entry's dropdown offset.
        PreviewCamoIndex = SelectedCamoIndex - 1;
    }

    UpdatePreviewMesh();
}

function BallisticWeapon GetOwnedAtelierWeapon()
{
    local Inventory Inv;
    local BallisticWeapon BW;

    if (PlayerOwner() == None || PlayerOwner().Pawn == None)
        return None;

    for (Inv = PlayerOwner().Pawn.Inventory; Inv != None; Inv = Inv.Inventory)
    {
        BW = BallisticWeapon(Inv);

        if (BW != None && BW.Class == SelectedWeapon)
            return BW;
    }

    return None;
}

function ApplyAtelierCamoMaterials(class<BW_Camo> CamoClass)
{
    local int i;
    local int MaterialIndex;
    local Material CamoMaterial;

    if (PreviewActor == None || CamoClass == None)
        return;

    for (i = 0; i < CamoClass.default.AtelierMaterials.Length; i++)
    {
        MaterialIndex = CamoClass.default.AtelierMaterials[i].MaterialIndex;

        if (MaterialIndex < 0)
            continue;

        if (CamoClass.default.AtelierMaterials[i].MaterialReference == "")
            continue;

        CamoMaterial = Material(DynamicLoadObject(
            CamoClass.default.AtelierMaterials[i].MaterialReference,
            class'Material',
            true
        ));

        if (CamoMaterial == None)
            continue;

        if (MaterialIndex >= PreviewActor.Skins.Length)
            PreviewActor.Skins.Length = MaterialIndex + 1;

        PreviewActor.Skins[MaterialIndex] = CamoMaterial;
    }
}


//=============================================================================
// GUI LIST SELECTION
//=============================================================================

function WeaponListChanged(GUIComponent Sender)
{
    local int ListIndex;
    local int WeaponIndex;

    if (bUpdatingWeaponList)
        return;

    if (WeaponList == None || WeaponList.List == None)
        return;

    ListIndex = WeaponList.List.Index;

    if (ListIndex < 0
        || ListIndex >= AtelierRowWeaponIndices.Length)
        return;

    WeaponIndex = AtelierRowWeaponIndices[ListIndex];

    if (WeaponIndex == -1)
    {
        if (SelectedWeaponIndex != -1)
            SelectWeapon(SelectedWeaponIndex);

        return;
    }

    SelectWeapon(WeaponIndex);
}


//=============================================================================
// SELECT WEAPON
//=============================================================================

function SelectWeapon(int NewIndex)
{
    local int i;
    local int ListIndex;

    if (AtelierWeapons.Length == 0)
    {
        SelectedWeapon = None;
        SelectedWeaponIndex = -1;

        UpdateWeaponInfo();
        return;
    }

    if (NewIndex < 0)
        NewIndex = 0;

    if (NewIndex >= AtelierWeapons.Length)
        NewIndex = AtelierWeapons.Length - 1;

    SelectedWeaponIndex = NewIndex;
    SelectedWeapon = AtelierWeapons[SelectedWeaponIndex];

    // Reset preview zoom for the newly selected weapon.
    PreviewDistance = 50;

    // Find the corresponding GUI row.
    ListIndex = -1;

    for (i = 0; i < AtelierRowWeaponIndices.Length; i++)
    {
        if (AtelierRowWeaponIndices[i] == SelectedWeaponIndex)
        {
            ListIndex = i;
            break;
        }
    }

    if (WeaponList != None
        && WeaponList.List != None
        && ListIndex != -1)
    {
        bUpdatingWeaponList = true;

        WeaponList.List.SetIndex(ListIndex);

        bUpdatingWeaponList = false;
    }

	PopulateCamoList();

    UpdateWeaponInfo();
}


//=============================================================================
// NAVIGATION
//=============================================================================

function NextWeapon()
{
    SelectWeapon(SelectedWeaponIndex + 1);
}

function PreviousWeapon()
{
    SelectWeapon(SelectedWeaponIndex - 1);
}


//=============================================================================
// UPDATE WEAPON INFORMATION
//=============================================================================

function UpdateWeaponInfo()
{
    if (SelectedWeapon == None)
    {
        if (WeaponNameLabel != None)
            WeaponNameLabel.Caption = "No weapon selected";

        if (WeaponDescriptionLabel != None)
            WeaponDescriptionLabel.Caption = "";

        UpdatePreviewMesh();
        return;
    }

    if (WeaponNameLabel != None)
        WeaponNameLabel.Caption = SelectedWeapon.default.ItemName;

    if (WeaponDescriptionLabel != None)
        WeaponDescriptionLabel.Caption =
            SelectedWeapon.default.Description;

    UpdatePreviewMesh();
}


//=============================================================================
// CLEANUP
//=============================================================================

event Closed(GUIComponent Sender, bool bCancelled)
{
    Super.Closed(Sender, bCancelled);

    if (PreviewActor != None)
        PreviewActor.bHidden = true;
}

event Free()
{
    if (PreviewActor != None)
    {
        PreviewActor.Destroy();
        PreviewActor = None;
    }

    Super.Free();
}


defaultproperties
{
    SelectedWeaponIndex=-1
    PreviewSpinSpeed=3500
    PreviewDistance=50

    PreviewRotateSensitivity=48
    PreviewPanSensitivity=0.12
    PreviewZoomStep=5

    //=============================================================
    // WEAPON LIST TITLE
    //=============================================================

    Begin Object Class=GUILabel Name=AtelierListTitle
		Caption="Weapon Inventory"
		WinLeft=0.000394
		WinTop=0.004750
		WinWidth=0.162886
		WinHeight=35.0
		TextColor=(B=158,G=176,R=175)
	End Object
	WeaponListLabel=AtelierListTitle

    //=============================================================
    // WEAPON LIST
    //=============================================================

    Begin Object Class=GUIListBox Name=AtelierWeaponList
        DefaultListClass="BW_Muts_KF.BW_AtelierWeaponList"
        WinLeft=0.000108
        WinTop=0.070841
        WinWidth=0.328204
        WinHeight=0.521856
        bSorted=False
        bInitializeList=False
        bVisibleWhenEmpty=True
    End Object
    WeaponList=AtelierWeaponList

    //=============================================================
    // WEAPON LIST BACKGROUND
    //=============================================================

    Begin Object Class=GUIImage Name=AtelierListBG
        Image=Texture'KF_InterfaceArt_tex.Menu.Thick_border_Transparent'
        ImageStyle=ISTY_Stretched
        WinLeft=-0.00450
        WinTop=-0.003371
        WinWidth=0.336905
        WinHeight=0.752000
    End Object
    WeaponListBackground=AtelierListBG

    //=============================================================
    // WEAPON NAME
    //=============================================================

    Begin Object Class=GUILabel Name=AtelierWeaponName
        Caption="No weapon selected"
        WinLeft=0.33400
        WinTop=0.70000
        WinWidth=0.331023
        WinHeight=0.05000
        TextColor=(B=158,G=176,R=175)
        TextFont="UT2SmallFont"
        FontScale=FNS_Medium
    End Object
    WeaponNameLabel=AtelierWeaponName

    //=============================================================
    // WEAPON DESCRIPTION BACKGROUND
    //=============================================================

    Begin Object Class=GUIImage Name=AtelierDescriptionFrame
        Image=Texture'KF_InterfaceArt_tex.Menu.Med_border_Transparent'
        ImageStyle=ISTY_Stretched
        WinLeft=0.33400
        WinTop=0.76000
        WinWidth=0.331023
        WinHeight=0.12000
    End Object
    WeaponDescriptionBackground=AtelierDescriptionFrame

    //=============================================================
    // WEAPON DESCRIPTION
    //=============================================================

    Begin Object Class=GUILabel Name=AtelierWeaponDescriptionText
        Caption=""
        WinLeft=0.34500
        WinTop=0.78000
        WinWidth=0.30900
        WinHeight=0.08000
        TextColor=(B=158,G=176,R=175)
        TextFont="UT2SmallFont"
        FontScale=FNS_Medium
    End Object
    WeaponDescriptionLabel=AtelierWeaponDescriptionText

	//=============================================================
    // WEAPON PREVIEW FRAME
    //=============================================================

    Begin Object Class=GUIImage Name=AtelierPreviewFrame
        Image=Texture'KF_InterfaceArt_tex.Menu.Med_border_Transparent'
        ImageStyle=ISTY_Stretched
        RenderWeight=0.05
        WinLeft=0.33400
        WinTop=0.10100
        WinWidth=0.331023
        WinHeight=0.588486
    End Object
    PreviewFrame=AtelierPreviewFrame

    //=============================================================
    // WEAPON PREVIEW BACKGROUND
    //=============================================================

    Begin Object Class=GUIImage Name=AtelierPreviewBG
        RenderWeight=0.10
        WinLeft=0.350551
        WinTop=0.112031
        WinWidth=0.297921
        WinHeight=0.566403
    End Object
    PreviewBackground=AtelierPreviewBG

    //=============================================================
    // ATELIER DESCRIPTION BACKGROUND
    //=============================================================

    Begin Object Class=GUIImage Name=AtelierInfoBG
        Image=Texture'KF_InterfaceArt_tex.Menu.Thin_border'
        ImageStyle=ISTY_Stretched
        WinLeft=-0.00450
        WinTop=0.748629
        WinWidth=0.336905
        WinHeight=0.175577
    End Object
    AtelierDescriptionBackground=AtelierInfoBG

    //=============================================================
    // ATELIER DESCRIPTION TEXT
    //=============================================================

    Begin Object Class=GUIScrollTextBox Name=AtelierInfoText
        WinLeft=0.004946
        WinTop=0.758629
        WinWidth=0.317000
        WinHeight=0.155577
        bNoTeletype=True
        bScaleToParent=True
        bBoundToParent=True
        CharDelay=0.005
        EOLDelay=0.0075
        RepeatDelay=0
        bVisibleWhenEmpty=False
        FontScale=FNS_Medium
        StyleName="TraderNoBackground"
    End Object
    AtelierDescriptionText=AtelierInfoText
	
	//=============================================================
	// CAMO SELECTION LABEL
	//=============================================================

	Begin Object Class=GUILabel Name=AtelierCamoLabel
		Caption="Camo Selection"
		WinLeft=0.68000
		WinTop=0.70000
		WinWidth=0.11000
		WinHeight=0.04500
		TextColor=(B=158,G=176,R=175)
		TextFont="UT2SmallFont"
		FontScale=FNS_Medium
	End Object
	CamoSelectionLabel=AtelierCamoLabel

	//=============================================================
	// CAMO SELECTION DROPDOWN
	//=============================================================

	Begin Object Class=GUIComboBox Name=AtelierCamoCombo
		WinLeft=0.79000
		WinTop=0.70000
		WinWidth=0.18000
		WinHeight=0.04500
		bReadOnly=True
		bValueReadOnly=False
		Hint="Select a camo to preview"
	End Object
	CamoSelectionCombo=AtelierCamoCombo
	
	//=============================================================
	// CAMO PAINT BUTTON
	//=============================================================
	
	Begin Object Class=GUIButton Name=AtelierCamoPaintButton
		Caption="Paint"
		WinLeft=0.79000
		WinTop=0.75500
		WinWidth=0.18000
		WinHeight=0.04500
		Hint="Apply the selected camo"
	End Object
	CamoPaintButton=AtelierCamoPaintButton
}