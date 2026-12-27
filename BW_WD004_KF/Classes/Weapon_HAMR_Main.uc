class Weapon_HAMR_Main extends BallisticWeapon;

//=============================================================================
// VARIABLES
//=============================================================================

var() name Shells[3];
var bool bPendingShellLoad;

var float ScopeYaw;
var float ScopeTargetYaw;
var float TextureScopeMarkerRadius;
var bool bWasScopeActive;
var bool bWasTexturedScopeActive;

var() Texture RulerTex;
var() Texture PointerTex;

var() BUtil.FullSound ShellOutSound;
var() BUtil.FullSound ShellLoadSound;

struct BeaconInfo
{
    var Weapon_HAMR_Beacon Beacon;
    var Weapon_HAMR_BeaconTrail Trail;
    var Weapon_HAMR_ExplodeSphere Sphere;
    var Rotator Aim;
    var Vector Start;
    var Vector Hit;
    var float StartTime;
    var float HitTime;
    var float Range;
};

var array<BeaconInfo> Beacons;


//=============================================================================
// SCOPE ROTATION
//=============================================================================

simulated event Tick(float DeltaTime)
{
    local float YawStep;
    local Rotator ScopeRot;

    Super.Tick(DeltaTime);

    // Set target immediately when aiming state changes.
    if (bAimingRifle)
        ScopeTargetYaw = 0;
    else
        ScopeTargetYaw = 15473;

    // Smoothly rotate over approximately 0.5 seconds.
    YawStep = 154730.0 * DeltaTime;

    if (ScopeYaw < ScopeTargetYaw)
        ScopeYaw = FMin(ScopeYaw + YawStep, ScopeTargetYaw);
    else if (ScopeYaw > ScopeTargetYaw)
        ScopeYaw = FMax(ScopeYaw - YawStep, ScopeTargetYaw);

    // Apply rotation to the Scope bone.
    ScopeRot.Pitch = 0;
    ScopeRot.Yaw = int(ScopeYaw);
    ScopeRot.Roll = 0;

    SetBoneRotation('Scope', ScopeRot);
}


//=============================================================================
// BEACON TRACKING
//=============================================================================

simulated function bool IsHAMRScopeActive()
{
    local PlayerController PC;

    if (Instigator == None)
        return false;

    PC = PlayerController(Instigator.Controller);

    if (PC == None)
        return false;

    return (
        bScoped
        && ScopeTextureOverlay != None
        && PC.DesiredFOV == PlayerIronSightFOV
        && bAimingRifle
        && !bBWThirdPersonCamera
    );
}

simulated function bool IsHAMRFirstPersonScopeActive()
{
    if (Instigator == None)
        return false;

    if (!Instigator.IsFirstPerson() || bBWThirdPersonCamera)
        return false;

    return (
        IsHAMRScopeActive()
        || (UsesModelScope() && bAimingRifle)
    );
}

simulated function DestroyBeaconAt(int Index)
{
    local Weapon_HAMR_Beacon Beacon;
    local Weapon_HAMR_BeaconTrail Trail;
    local Weapon_HAMR_ExplodeSphere Sphere;

    if (Index < 0 || Index >= Beacons.Length)
        return;

    Beacon = Beacons[Index].Beacon;
    Trail = Beacons[Index].Trail;
    Sphere = Beacons[Index].Sphere;

    if (Beacon != None)
        Beacon.Destroy();

    if (Trail != None)
        Trail.Destroy();

    if (Sphere != None)
        Sphere.Destroy();
}

simulated function ClearBeacons()
{
    while (Beacons.Length > 0)
    {
        DestroyBeaconAt(0);
        Beacons.Remove(0, 1);
    }
}

simulated function AddBeacon
(
    Weapon_HAMR_Beacon Beacon,
    Vector Start,
    Rotator Aim,
    Weapon_HAMR_BeaconTrail Trail
)
{
    local int i;

    // Remove the oldest beacon when the limit is reached.
    if (Beacons.Length >= 3)
    {
        DestroyBeaconAt(0);
        Beacons.Remove(0, 1);
    }

    i = Beacons.Length;
    Beacons.Length = i + 1;

    Beacons[i].Beacon = Beacon;
    Beacons[i].Trail = Trail;
    Beacons[i].Aim = Aim;
    Beacons[i].Start = Start;
    Beacons[i].StartTime = Level.TimeSeconds;

    if (Trail != None)
		Trail.bHidden = !IsHAMRFirstPersonScopeActive();
}

simulated function BeaconHit
(
    Weapon_HAMR_Beacon Beacon,
    Vector HitLocation,
    Weapon_HAMR_ExplodeSphere Sphere
)
{
    local int i;

    for (i = 0; i < Beacons.Length; i++)
    {
        if (Beacons[i].Beacon == Beacon)
        {
            Beacons[i].Hit = HitLocation;
            Beacons[i].HitTime = Level.TimeSeconds;
            Beacons[i].Range = VSize(HitLocation - Beacons[i].Start);
            Beacons[i].Sphere = Sphere;

            if (Sphere != None)
				Sphere.bHidden = !IsHAMRFirstPersonScopeActive();

            return;
        }
    }

    // The beacon is no longer tracked, so discard its sphere.
    if (Sphere != None)
        Sphere.Destroy();
}

simulated event WeaponTick(float DT)
{
    local int i;
    local bool bScopeActive;
    local bool bTexturedScopeActive;
    local PlayerController PC;

    Super.WeaponTick(DT);

    PC = PlayerController(Instigator.Controller);

    bTexturedScopeActive =
        Instigator != None
        && Instigator.IsFirstPerson()
        && !bBWThirdPersonCamera
        && PC != None
        && bScoped
        && ScopeTextureOverlay != None
        && KFScopeDetail == KF_TextureScope
        && PC.DesiredFOV == PlayerIronSightFOV
        && bAimingRifle;

    // Hide all physical shells while using the textured scope.
    if (bTexturedScopeActive)
    {
        for (i = 0; i < 3; i++)
            SetBoneScale(i, 0.0, Shells[i]);
    }
    // Restore normal shell visibility when leaving the textured scope.
    else if (bWasTexturedScopeActive)
    {
        UpdateShellVisibility(MagAmmoRemaining);
    }

    bWasTexturedScopeActive = bTexturedScopeActive;

    bScopeActive = IsHAMRScopeActive()
        || (UsesModelScope() && bAimingRifle && !bBWThirdPersonCamera);

    // Permanently remove beacon effects when leaving the scope.
    if (bWasScopeActive && !bScopeActive)
    {
        ClearBeacons();
    }

    bWasScopeActive = bScopeActive;

    // Keep rendered-scope effects hidden in the world.
    // Textured-scope behaviour remains unchanged.
    for (i = 0; i < Beacons.Length; i++)
    {
        if (Beacons[i].Trail != None)
            Beacons[i].Trail.bHidden =
                UsesModelScope() || !IsHAMRFirstPersonScopeActive();

        if (Beacons[i].Sphere != None)
            Beacons[i].Sphere.bHidden =
                UsesModelScope() || !IsHAMRFirstPersonScopeActive();
    }
}

simulated event RenderTexture(ScriptedTexture Tex)
{
    local int i;
    local float VP, RefPoint, YS;
    local float TravelTime, BeaconAngle;
    local float PortalFOV, FocalLength;
    local float ViewX, ViewY, ViewZ;
    local float ScreenX, ScreenY;
    local int XL, YL;
    local string S;
    local Font ScopeFont, BeaconFont;
    local Color DrawColor;
    local Vector CameraLocation;
    local Vector CameraX, CameraY, CameraZ;
    local Vector BeaconOffset;
    local Rotator CameraRotation;

    // Temporarily reveal effects only for first-person rendered scopes.
    if (UsesModelScope() && IsHAMRFirstPersonScopeActive())
    {
        for (i = 0; i < Beacons.Length; i++)
        {
            if (Beacons[i].Trail != None)
                Beacons[i].Trail.bHidden = False;

            if (Beacons[i].Sphere != None)
                Beacons[i].Sphere.bHidden = False;
        }
    }

    // Render the scope view.
    Super.RenderTexture(Tex);

    if (Tex != None && Instigator != None)
    {
        // Ruler follows scope movement.
        VP = Instigator.GetViewRotation().Pitch;

        if (VP > 32768)
            VP -= 65536;

        RefPoint = 1280 - (VP - 182.0444) * 0.15625;
        YS = (float(Tex.VSize) / Tex.USize) * 512;

        // Elevation ruler.
        if (RulerTex != None)
        {
            DrawColor.R = 255;
            DrawColor.G = 0;
            DrawColor.B = 0;
            DrawColor.A = 255;

            Tex.DrawTile(
                Tex.USize * 0.05,
                0,
                Tex.USize * 0.88,
                Tex.VSize,
                0,
                RefPoint - YS,
                1024,
                YS * 2,
                RulerTex,
                DrawColor
            );
        }

        // Elevation pointers.
        if (PointerTex != None)
        {
            DrawColor.R = 255;
            DrawColor.G = 255;
            DrawColor.B = 0;
            DrawColor.A = 255;

            // Left pointer.
            Tex.DrawTile(
                0,
                Tex.VSize / 2 - 24,
                51 * 0.8,
                48,
                0, 0, 34, 32,
                PointerTex,
                DrawColor
            );

            // Right pointer.
            Tex.DrawTile(
                Tex.USize - 51,
                Tex.VSize / 2 - 24,
                51 * 0.8,
                48,
                30, 0, 34, 32,
                PointerTex,
                DrawColor
            );
        }

        // Current elevation reading.
        VP *= 0.0054931640625;
        S = string(VP);

        ScopeFont = class'HudBase'.static.LoadFontStatic(4);

        Tex.TextSize(S, ScopeFont, XL, YL);

        DrawColor.R = 255;
        DrawColor.G = 255;
        DrawColor.B = 255;
        DrawColor.A = 255;

        Tex.DrawText(
            Tex.USize * 0.05 + 30,
            Tex.VSize / 2 - YL - 26,
            S,
            ScopeFont,
            DrawColor
        );

        //=============================================================
        // BEACON INFORMATION
        //=============================================================

        if (UsesModelScope() && IsHAMRFirstPersonScopeActive())
        {
            // Use the exact camera position and rotation used by DrawPortal.
            CameraLocation = Instigator.Location + Instigator.EyePosition();
            CameraRotation = Instigator.GetViewRotation();

            GetAxes(CameraRotation, CameraX, CameraY, CameraZ);

            // Match the portal's effective FOV.
            PortalFOV = ScopePortalFOV;

            if (ScopePortalFOVHigh > 0.0)
                PortalFOV = ScopePortalFOVHigh;

            // Calculate the horizontal focal length in texture pixels.
            FocalLength = (float(Tex.USize) * 0.5)
                / Tan(PortalFOV * 0.008726646);

            BeaconFont = class'HudBase'.static.LoadFontStatic(3);

            DrawColor.R = 255;
            DrawColor.G = 192;
            DrawColor.B = 0;
            DrawColor.A = 255;

            for (i = 0; i < Beacons.Length; i++)
            {
                if (Beacons[i].Sphere == None)
                    continue;

                // Convert the impact position into camera-relative coordinates.
                BeaconOffset = Beacons[i].Hit - CameraLocation;

                ViewX = BeaconOffset dot CameraX;
                ViewY = BeaconOffset dot CameraY;
                ViewZ = BeaconOffset dot CameraZ;

                // Ignore impacts behind the camera.
                if (ViewX <= 0.0)
                    continue;

                // Project the impact position onto the rendered scope.
                ScreenX = (Tex.USize * 0.5)
                    + (ViewY * FocalLength / ViewX);

                ScreenY = (Tex.VSize * 0.5)
                    - (ViewZ * FocalLength / ViewX);

                // Ignore impacts outside the rendered scope.
                if (ScreenX < 0 || ScreenX > Tex.USize)
                    continue;

                if (ScreenY < 0 || ScreenY > Tex.VSize)
                    continue;

                // Distance.
                S = string(Beacons[i].Range / 44.0) $ "m";

                Tex.TextSize(S, BeaconFont, XL, YL);

                Tex.DrawText(
                    ScreenX - XL / 2,
                    ScreenY - YL,
                    S,
                    BeaconFont,
                    DrawColor
                );

                // Beacon travel time.
                TravelTime = Beacons[i].HitTime - Beacons[i].StartTime;
                S = string(TravelTime) $ "s";

                Tex.TextSize(S, BeaconFont, XL, YL);

                Tex.DrawText(
                    ScreenX - XL / 2,
                    ScreenY,
                    S,
                    BeaconFont,
                    DrawColor
                );

                // Impact elevation.
                BeaconAngle = Beacons[i].Aim.Pitch;

                if (BeaconAngle > 32768)
                    BeaconAngle -= 65536;

                BeaconAngle *= 0.0054931640625;

                S = string(BeaconAngle) $ " deg";

                Tex.TextSize(S, BeaconFont, XL, YL);

                Tex.DrawText(
                    ScreenX - XL / 2,
                    ScreenY + YL,
                    S,
                    BeaconFont,
                    DrawColor
                );
            }
        }
    }

    // Restore normal world visibility after rendering.
    for (i = 0; i < Beacons.Length; i++)
    {
        if (Beacons[i].Trail != None)
            Beacons[i].Trail.bHidden =
                UsesModelScope() || !IsHAMRFirstPersonScopeActive();

        if (Beacons[i].Sphere != None)
            Beacons[i].Sphere.bHidden =
                UsesModelScope() || !IsHAMRFirstPersonScopeActive();
    }
}


//=============================================================================
// TEXTURED SCOPE
//=============================================================================

simulated event RenderOverlays(Canvas C)
{
    local PlayerController PC;

    Super.RenderOverlays(C);

    if (Instigator == None)
        return;

    PC = PlayerController(Instigator.Controller);

    if (PC == None)
        return;

    if (bScoped
        && ScopeTextureOverlay != None
        && KFScopeDetail == KF_TextureScope
        && PC.DesiredFOV == PlayerIronSightFOV
        && bAimingRifle
        && !bBWThirdPersonCamera)
    {
        DrawTextureScopeBeacons(C);
    }
}

simulated function DrawTextureScopeBeacons(Canvas C)
{
    local int i;
    local vector V;
    local float ScopeLeft, ScopeSize;
    local float ScaleFactor;
    local float VP, RefPoint, YS;
    local float XL, YL;
    local float TravelTime;
    local string S;

    if (Instigator == None || C == None)
        return;

    // Textured scope aperture.
    ScopeLeft = (C.SizeX - C.SizeY) / 2;
    ScopeSize = C.SizeY;
    ScaleFactor = ScopeSize / 1024.0;

    // Calculate elevation.
    VP = Instigator.GetViewRotation().Pitch;

    if (VP > 32768)
        VP -= 65536;

    RefPoint = 1280 - VP * 0.0625;
    YS = 512;

    // Draw moving elevation ruler.
    if (RulerTex != None)
    {
        C.SetPos(ScopeLeft, 0);
        C.SetDrawColor(255, 0, 0, 255);
        C.DrawTile(
            RulerTex,
            ScopeSize,
            ScopeSize,
            0,
            RefPoint - YS,
            1024,
            YS * 2
        );
    }

    // Draw left and right elevation pointers.
    if (PointerTex != None)
    {
        C.SetDrawColor(255, 255, 0, 255);

        C.SetPos(
            ScopeLeft,
            ScopeSize / 2 - ScaleFactor * 24
        );

        C.DrawTile(
            PointerTex,
            51 * ScaleFactor,
            48 * ScaleFactor,
            0, 0, 34, 32
        );

        C.SetPos(
            ScopeLeft + ScopeSize - 51 * ScaleFactor,
            ScopeSize / 2 - ScaleFactor * 24
        );

        C.DrawTile(
            PointerTex,
            51 * ScaleFactor,
            48 * ScaleFactor,
            30, 0, 34, 32
        );
    }

    // Current elevation reading.
    VP *= 0.0054931640625;

    C.Font = GetFontSizeIndex(
        C,
        -3 + int(2 * class'HUD'.default.HudScale)
    );

    C.TextSize(VP, XL, YL);

    C.SetPos(
        ScopeLeft + ScaleFactor * 4,
        ScopeSize / 2 - YL - ScaleFactor * 20
    );

    C.SetDrawColor(255, 255, 255, 255);
    C.DrawText(VP);

    // Beacon information.
    C.Font = GetFontSizeIndex(
        C,
        -4 + int(2 * class'HUD'.default.HudScale)
    );

    C.SetDrawColor(255, 192, 0, 255);

    for (i = 0; i < Beacons.Length; i++)
    {
        if (Beacons[i].Sphere == None)
            continue;

        V = C.WorldToScreen(Beacons[i].Hit);

        if (V.X < ScopeLeft || V.X > ScopeLeft + ScopeSize)
            continue;

        if (V.Y < 0 || V.Y > ScopeSize)
            continue;

        // Distance.
        S = string(Beacons[i].Range / 44.0) $ "m";

        C.TextSize(S, XL, YL);
        C.SetPos(V.X - XL / 2, V.Y - YL);
        C.DrawText(S);

        // Beacon travel time.
        TravelTime = Beacons[i].HitTime - Beacons[i].StartTime;
        S = string(TravelTime) $ "s";

        C.TextSize(S, XL, YL);
        C.SetPos(V.X - XL / 2, V.Y);
        C.DrawText(S);

        // Impact elevation.
        VP = Beacons[i].Aim.Pitch;

        if (VP > 32768)
            VP -= 65536;

        VP *= 0.0054931640625;

        S = string(VP) $ " deg";

        C.TextSize(S, XL, YL);
        C.SetPos(V.X - XL / 2, V.Y + YL);
        C.DrawText(S);
    }
}

simulated function Destroyed()
{
    ClearBeacons();

    Super.Destroyed();
}


//=============================================================================
// SOUND NOTIFICATIONS
//=============================================================================

simulated function Notify_ShellOut()
{
    class'BUtil'.static.PlayFullSound(self, ShellOutSound, true);
}

simulated function Notify_ShellLoad()
{
    class'BUtil'.static.PlayFullSound(self, ShellLoadSound, true);
}


//=============================================================================
// SHELL VISIBILITY
//=============================================================================

simulated function BringUp(optional Weapon PrevWeapon)
{
    Super.BringUp(PrevWeapon);

    if (MagAmmoRemaining < 1)
        bPendingShellLoad = true;
}

simulated function UpdateShellVisibility(int AmmoCount)
{
    // Shell1
    if (AmmoCount <= 1)
        SetBoneScale(0, 0.0, Shells[0]);
    else
        SetBoneScale(0, 1.0, Shells[0]);

    // Shell2
    if (AmmoCount <= 2)
        SetBoneScale(1, 0.0, Shells[1]);
    else
        SetBoneScale(1, 1.0, Shells[1]);

    // Shell3
    if (AmmoCount <= 3)
        SetBoneScale(2, 0.0, Shells[2]);
    else
        SetBoneScale(2, 1.0, Shells[2]);
}

simulated function PlayReload()
{
    local int i;

    SetBoneScale(2, 1.0, Shells[2]);

    for (i = 0; i < 2; i++)
    {
        if (bPendingShellLoad)
        {
            if (MagAmmoRemaining <= i)
                SetBoneScale(i, 0.0, Shells[i]);
            else
                SetBoneScale(i, 1.0, Shells[i]);
        }
        else
        {
            if (MagAmmoRemaining - 1 <= i)
                SetBoneScale(i, 0.0, Shells[i]);
            else
                SetBoneScale(i, 1.0, Shells[i]);
        }
    }
}

simulated function PlayShovelLoop()
{
    local int i;

    for (i = 0; i < 2; i++)
    {
        if (bPendingShellLoad)
        {
            if (MagAmmoRemaining <= i)
                SetBoneScale(i, 0.0, Shells[i]);
            else
                SetBoneScale(i, 1.0, Shells[i]);
        }
        else
        {
            if (MagAmmoRemaining - 1 <= i)
                SetBoneScale(i, 0.0, Shells[i]);
            else
                SetBoneScale(i, 1.0, Shells[i]);
        }
    }

    PlayAnim(GetShovelReloadLoopAnimation(), ReloadAnimRate, 0.0);
}

simulated function PlayShovelEnd()
{
    local int i;

    for (i = 0; i < 3; i++)
    {
        if (bPendingShellLoad)
        {
            if (MagAmmoRemaining <= i)
                SetBoneScale(i, 0.0, Shells[i]);
            else
                SetBoneScale(i, 1.0, Shells[i]);
        }
        else
        {
            if (MagAmmoRemaining - 1 <= i)
                SetBoneScale(i, 0.0, Shells[i]);
            else
                SetBoneScale(i, 1.0, Shells[i]);
        }
    }

    PlayAnim(GetShovelReloadEndAnimation(), ReloadAnimRate, 0.0);
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame;
    local float Rate;
    local Weapon_HAMR_PrimaryFire HAMRFire;

    if (Channel == 0)
    {
        GetAnimParams(0, AnimName, Frame, Rate);

        // FIRING - update shells at the end of the firing animation.
        HAMRFire = Weapon_HAMR_PrimaryFire(FireMode[0]);

        if (HAMRFire != None &&
            (AnimName == HAMRFire.FireAnim ||
             AnimName == HAMRFire.LastShotAnim))
        {
            UpdateShellVisibility(MagAmmoRemaining);
        }
    }

    Super.AnimEnd(Channel);
}

simulated function PlayShovelReloadLoopAnimation()
{
    Super.PlayShovelReloadLoopAnimation();

    // Shell1
    if (bShovelReloadEmptyStart)
    {
        if (MagAmmoRemaining >= 1)
            SetBoneScale(0, 1.0, Shells[0]);
    }
    else
    {
        if (MagAmmoRemaining >= 2)
            SetBoneScale(0, 1.0, Shells[0]);
    }

    // Shell2
    if (bShovelReloadEmptyStart)
    {
        if (MagAmmoRemaining >= 2)
            SetBoneScale(1, 1.0, Shells[1]);
    }
    else
    {
        if (MagAmmoRemaining >= 3)
            SetBoneScale(1, 1.0, Shells[1]);
    }

    // Shell3 always appears when the reload loop starts.
    SetBoneScale(2, 1.0, Shells[2]);
}

simulated function PlayShovelReloadEndAnimation()
{
    Super.PlayShovelReloadEndAnimation();

    // Restore normal shell visibility thresholds.
    UpdateShellVisibility(MagAmmoRemaining);
}

function AttachToPawn(Pawn P)
{
    local name BoneName;

    Instigator = P;

    if (ThirdPersonActor == None)
    {
        ThirdPersonActor = Spawn(AttachmentClass, Owner);
        InventoryAttachment(ThirdPersonActor).InitFor(self);
    }
    else
        ThirdPersonActor.NetUpdateTime = Level.TimeSeconds - 1;

    BoneName = 'CHR_RArmCollar';
    P.AttachToBone(ThirdPersonActor, BoneName);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Shells(0)="Shell1"
    Shells(1)="Shell2"
    Shells(2)="Shell3"
	
	RulerTex=Texture'BWKF_WD004_HAMR_T.Scope.Lines'
	PointerTex=Texture'BWKF_WD004_HAMR_T.Scope.Pointer'
	TextureScopeMarkerRadius=0.35

    FireModeClass(0)=Class'BW_WD004_KF.Weapon_HAMR_PrimaryFire'
    FireModeClass(1)=Class'BW_WD004_KF.Weapon_HAMR_SecondaryFire'
    MeleeFireClass=Class'BW_WD004_KF.Weapon_HAMR_MeleeFire'
    PickupClass=Class'BW_WD004_KF.Weapon_HAMR_Pickup'
    AttachmentClass=Class'BW_WD004_KF.Weapon_HAMR_Attachment'

    WeaponReloadAnim=HAMR_BW_Reload
    ItemName="J2329-HAMR"
    Description="J2329-HAMR||Manufacturer: UTC Defense Tech|Primary: Single Artillery Shell|Secondary: Deploy Turret||This heavy construct was designed for infantry use, to combat vehicles and large Cryon troops. After several failed designs and attempts, resulting in weapons which were far too heavy and cumbersome for infantry use, the HAMR was built. This new weapon could be carried by infantry, and could be deployed with the sturdy legs mounted underneath the weapon. The weapon can still be fired when mounted on the soldiers shoulder, but it generates extreme recoil, and leaves the users aim in complete disarray. The optical system mounted on the weapon, allows the user to viem from a remote screen attached to the soldiers helmet. Besides a zooming scope, the optical system also features an angle indicator and range finder, allowing the user to pitch the weapon as necessary depending on an inputed distance."

    MagCapacity=5

    Mesh=Mesh'BWKF_WD004_HAMR_A.HAMR_FP_Mesh'
    bShovelLoadPrimary=True

    WeaponModes(0)=(ModeName="Heavy Artillery",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000,bUnavailable=True)
    WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
    WeaponModes(3)=(ModeName="Gas Shell",ModeID="WM_SemiAuto",Value=1.000000,bUnavailable=True)

    bShowAmmoAsRounds=True

    CurrentWeaponMode=0

    Priority=13
    InventoryGroup=4
    GroupOffset=12
    Weight=13.000000
    bModeZeroCanDryFire=True

    PlayerIronSightFOV=35
    ZoomTime=0.55
    FastZoomOutTime=0.45
    bHasAimingMode=True
	PutDownTime=1.300000

    ShovelReloadStartAnimation=ReloadStart
    ShovelReloadLoopAnimation=ReloadLoop
    ShovelReloadEndAnimation=ReloadEnd
    ShovelReloadEmptyEndAnimation=ReloadEndEmpty
    bShovelLoadEmptyEnd=True
    bPlusOne=True

    HudImage=Texture'BWKF_WD004_HAMR_T.Icons.MedIcon_HAMR_Unselected'
    SelectedHudImage=Texture'BWKF_WD004_HAMR_T.Icons.MedIcon_HAMR_Selected'
    TraderInfoTexture=Texture'BWKF_WD004_HAMR_T.Icons.MedIcon_HAMR'
	
	AmmoIcon=Texture'BWKF_WD004_HAMR_T.Icons.Hud_ArtilleryShells'

    DrawScale=0.300000
    PlayerViewOffset=(X=20.000000,Y=6.000000,Z=0.000000)
    SelectSoundRef="BWKF_WD004_HAMR_SN.HAMR.Art-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)

    WeaponInertiaADSScale=0.01
    BobDamping=0.5

    SlideInSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-SlideClose',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
    SlideOutSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-SlideOpen',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
    ClipInSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-ShellIn')

    ShellOutSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-ShellOut',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
    ShellLoadSound=(Sound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-ShellLoad',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)

    bScoped=True
    ScopeTextureOverlay=Texture'BWKF_WD004_HAMR_T.Scope.HAMRScopeView'
    ScopeMaskMaterial=Texture'BWKF_WD004_HAMR_T.Scope.HAMRScopeViewRender'
    ScopeFallbackMaterial=Combiner'BWKF_WD004_HAMR_T.Scope.HAMRLens_cmb'
    ScopeLensMaterialID=2
    ScopePortalFOV=35.0
    ScopePortalFOVHigh=35.0
	
	bIsTier2Weapon=True
}