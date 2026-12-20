class BW_KFTab_Atelier extends UT2K4TabPanel;

//=============================================================================
// ATELIER - WEAPON SELECTION
//=============================================================================

var array< class<BallisticWeapon> > AtelierWeapons;

var class<BallisticWeapon> SelectedWeapon;
var int SelectedWeaponIndex;

var bool bUpdatingWeaponList;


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


//=============================================================================
// GUI COMPONENTS
//=============================================================================

var automated GUIListBox WeaponList;
var automated GUILabel WeaponNameLabel;
var automated GUILabel WeaponDescriptionLabel;
var automated GUILabel WeaponListLabel;
var automated GUIImage WeaponListBackground;
var automated GUIImage PreviewFrame;


//=============================================================================
// INITIALISATION
//=============================================================================

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    Super.InitComponent(MyController, MyOwner);

    OnKeyEvent = PreviewKeyEvent;

    if (WeaponList != None)
        WeaponList.OnChange = WeaponListChanged;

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

    // Only process input while the mouse is over the preview.
    if (Controller.MouseX < PreviewBackground.ActualLeft()
        || Controller.MouseX > PreviewBackground.ActualLeft()
            + PreviewBackground.ActualWidth()
        || Controller.MouseY < PreviewBackground.ActualTop()
        || Controller.MouseY > PreviewBackground.ActualTop()
            + PreviewBackground.ActualHeight())
        return false;

    // Middle mouse button
    if (Key == 4)
    {
        if (State == 1)
        {
            bPreviewMiddleDown = true;
            bPreviewMousePositionValid = false;
            bPreviewManualControl = true;

            LastPreviewInteractionTime =
                PlayerOwner().Level.TimeSeconds;
        }
        else if (State == 3)
        {
            bPreviewMiddleDown = false;
            bPreviewMousePositionValid = false;

            LastPreviewInteractionTime =
                PlayerOwner().Level.TimeSeconds;
        }

        return true;
    }

    // Mouse wheel up
    if (Key == 236 && State == 1)
    {
        PreviewDistance -= PreviewZoomStep;
        PreviewDistance = FMax(20, PreviewDistance);

        RegisterPreviewInteraction();
        return true;
    }

    // Mouse wheel down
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

    if (WeaponList == None || WeaponList.List == None)
        return;

    bUpdatingWeaponList = true;

    WeaponList.List.Clear();

    for (i = 0; i < AtelierWeapons.Length; i++)
    {
        if (AtelierWeapons[i] == None)
            continue;

        WeaponList.List.Add(AtelierWeapons[i].default.ItemName);
    }

    bUpdatingWeaponList = false;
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
// UPDATE PREVIEW MESH
//=============================================================================

function UpdatePreviewMesh()
{
    local class<BallisticPickup> AtelierPickupClass;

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

    PreviewActor.Skins[0] = None;
    PreviewActor.Skins[1] = None;

    PreviewActor.SetDrawType(DT_StaticMesh);

    PreviewActor.SetStaticMesh(
        AtelierPickupClass.default.AtelierMesh);

    PreviewActor.SetDrawScale(
        AtelierPickupClass.default.AtelierMeshScale);

    PreviewActor.SetDrawScale3D(vect(1,1,1));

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


//=============================================================================
// GUI LIST SELECTION
//=============================================================================

function WeaponListChanged(GUIComponent Sender)
{
    if (bUpdatingWeaponList)
        return;

    if (WeaponList == None || WeaponList.List == None)
        return;

    SelectWeapon(WeaponList.List.Index);
}


//=============================================================================
// SELECT WEAPON
//=============================================================================

function SelectWeapon(int NewIndex)
{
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

    if (WeaponList != None && WeaponList.List != None)
    {
        bUpdatingWeaponList = true;

        WeaponList.List.SetIndex(SelectedWeaponIndex);

        bUpdatingWeaponList = false;
    }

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


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    SelectedWeaponIndex=-1
    PreviewSpinSpeed=3500
    PreviewDistance=50

    PreviewRotateSensitivity=48
    PreviewPanSensitivity=0.12
    PreviewZoomStep=20

    Begin Object Class=GUILabel Name=AtelierListTitle
        Caption="Purchased Weapons"
        WinLeft=0.02
        WinTop=0.04
        WinWidth=0.28
        WinHeight=0.05
    End Object
    WeaponListLabel=AtelierListTitle

    Begin Object Class=GUIListBox Name=AtelierWeaponList
        DefaultListClass="BW_Muts_KF.BW_AtelierWeaponList"
        WinLeft=0.035
        WinTop=0.13
        WinWidth=0.25
        WinHeight=0.70
        bSorted=False
        bInitializeList=False
        bVisibleWhenEmpty=True
    End Object
    WeaponList=AtelierWeaponList

    Begin Object Class=GUIImage Name=AtelierListBG
        Image=Texture'KF_InterfaceArt_tex.Menu.Thick_border_Transparent'
        ImageStyle=ISTY_Stretched
        WinLeft=0.015
        WinTop=0.025
        WinWidth=0.29
        WinHeight=0.82
    End Object
    WeaponListBackground=AtelierListBG

    Begin Object Class=GUIImage Name=AtelierPreviewFrame
        Image=Texture'KF_InterfaceArt_tex.Menu.Med_border_Transparent'
        ImageStyle=ISTY_Stretched
        WinLeft=0.44375
        WinTop=0.222222
        WinWidth=0.3125
        WinHeight=0.555556
    End Object
    PreviewFrame=AtelierPreviewFrame

    Begin Object Class=GUILabel Name=AtelierWeaponName
        Caption="No weapon selected"
        WinLeft=0.33
        WinTop=0.04
        WinWidth=0.64
        WinHeight=0.06
        TextColor=(B=158,G=176,R=175)
        TextFont="UT2SmallFont"
        FontScale=FNS_Medium
    End Object
    WeaponNameLabel=AtelierWeaponName

    Begin Object Class=GUILabel Name=AtelierWeaponDescription
        Caption=""
        WinLeft=0.33
        WinTop=0.12
        WinWidth=0.64
        WinHeight=0.10
    End Object
    WeaponDescriptionLabel=AtelierWeaponDescription

    Begin Object Class=GUIImage Name=AtelierPreviewBG
        WinLeft=0.459375
        WinTop=0.232639
        WinWidth=0.2875
        WinHeight=0.534722
        bAcceptsInput=True
        bNeverFocus=False
        bCaptureMouse=True
        bTabStop=True
    End Object
    PreviewBackground=AtelierPreviewBG
}