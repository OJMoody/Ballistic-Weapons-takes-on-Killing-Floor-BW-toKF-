class Weapon_G5Bazooka_Main extends BallisticWeapon;

var() BUtil.FullSound	HatchSound;
var() BUtil.FullSound EmptyLoopLoadSound;
var bool bG5LaserWasOn;
var Weapon_G5Bazooka_LaserActor Laser;
var Weapon_G5Bazooka_LaserDot LaserDot;

var Projectile CurrentRocket;
var vector TargetLocation;
var float LastSendTargetTime;

var bool bG5EmptyReloadLoopPlayed;
var bool bG5CockLocked;
var bool bG5RocketNeedsCock;
var bool bG5ScopeZoomFinished;

var() BUtil.FullSound LockOnSound;
var() BUtil.FullSound LockOffSound;

var KFMonster G5LockTarget;
var float G5LockAcquireTime;
var float G5LockWindowEnd;
var float G5LockCooldownEnd;

var bool bG5TargetLocked;
var bool bG5TargetingEnabled;

var vector G5LockVisualLocation;
var float G5LockVisualExpandStart;
var bool bG5LockVisualExpanding;

var() Texture G5TargetboxTexture;
var() Texture G5LockboxTexture;

replication
{
    reliable if (Role < ROLE_Authority)
        ServerSetRocketTarget;
		
	reliable if (Role == ROLE_Authority)
		ClientSetCurrentRocket, ClientRocketDie, ClientStartG5Cock;
		
	reliable if (Role < ROLE_Authority)
		ServerSetG5ScopeFireModes;
}

simulated function ClientSwitchLaser()
{
    if (ThirdPersonActor != None)
        Weapon_G5Bazooka_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;

    if (bLaserOn)
        SpawnLaserDot();
    else
        KillLaserDot();
}

simulated function SpawnLaserDot(optional Vector Loc)
{
    if (LaserDot == None)
    {
        LaserDot = Spawn(
            class'Weapon_G5Bazooka_LaserDot',
            ,
            ,
            Loc
        );
    }
}

simulated function KillLaserDot()
{
    if (LaserDot != None)
    {
        LaserDot.Kill();
        LaserDot = None;
    }
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    Super.BringUp(PrevWeapon);

	if (Level.NetMode != NM_DedicatedServer)
	{
		if (MagAmmoRemaining > 1)
			SetBoneScale(0, 1.0, 'Rocket');
		else
			SetBoneScale(0, 0.0, 'Rocket');
	}

    if (Instigator != None &&
        Laser == None &&
        PlayerController(Instigator.Controller) != None)
    {
        Laser = Spawn(class'Weapon_G5Bazooka_LaserActor');
    }

    if (ThirdPersonActor != None)
        Weapon_G5Bazooka_Attachment(ThirdPersonActor).bLaserOn = bLaserOn;

    ClientSwitchLaser();
}

simulated function Vector ConvertFOVs(
    Vector InVec,
    float InFOV,
    float OutFOV,
    float Distance
)
{
    local Vector ViewLoc;
    local Vector OutVec;
    local Vector Dir;
    local Vector X;
    local Vector Y;
    local Vector Z;
    local Rotator ViewRot;

    ViewLoc = Instigator.Location + Instigator.EyePosition();
    ViewRot = Instigator.GetViewRotation();

    Dir = InVec - ViewLoc;

    GetAxes(ViewRot, X, Y, Z);

    OutVec.X = Distance / Tan(OutFOV * PI / 360);

    OutVec.Y =
        (Dir dot Y) *
        (Distance / Tan(InFOV * PI / 360)) /
        (Dir dot X);

    OutVec.Z =
        (Dir dot Z) *
        (Distance / Tan(InFOV * PI / 360)) /
        (Dir dot X);

    OutVec = OutVec >> ViewRot;

    return OutVec + ViewLoc;
}

simulated function DrawLaserSight(Canvas Canvas)
{
    local Vector HitLocation;
    local Vector Start;
    local Vector End;
    local Vector HitNormal;
    local Vector Scale3D;
    local Vector Loc;

    local Coords LaserCoords;
    local Actor Other;

    if (ClientState == WS_Hidden ||
        !bLaserOn ||
        Instigator == None ||
        Instigator.Controller == None ||
        Laser == None)
        return;

    // Laser origin on the G5 first-person mesh.
    LaserCoords = GetBoneCoords('Laser');

    Loc = LaserCoords.Origin;
    Start = Loc;

    End = Start + Normal(LaserCoords.XAxis) * 5000;

    Other = FireMode[0].Trace(
        HitLocation,
        HitNormal,
        End,
        Start,
        true
    );

    if (Other == None)
        HitLocation = End;
		
	// Update the seeker rocket's laser target.
    if (Role == ROLE_Authority)
        ServerSetRocketTarget(HitLocation);
    else
    {
        TargetLocation = HitLocation;

        if (Level.TimeSeconds - LastSendTargetTime > 0.04)
        {
            LastSendTargetTime = Level.TimeSeconds;
            ServerSetRocketTarget(HitLocation);
        }
    }

    if (LaserDot == None)
        SpawnLaserDot(HitLocation);

    if (LaserDot != None)
    {
        LaserDot.SetLocation(HitLocation);

        Canvas.DrawActor(
            LaserDot,
            false,
            false,
            Instigator.Controller.FovAngle
        );
    }

    Laser.SetLocation(Loc);

    HitLocation = ConvertFOVs(
        HitLocation,
        Instigator.Controller.FovAngle,
        DisplayFOV,
        400
    );

    Laser.SetRotation(Rotator(HitLocation - Loc));

    Scale3D.X = VSize(HitLocation - Loc) / 128;
    Scale3D.Y = 1.0;
    Scale3D.Z = 1.0;

    Laser.SetDrawScale3D(Scale3D);

    Canvas.DrawActor(
        Laser,
        false,
        false,
        DisplayFOV
    );
}

simulated event RenderOverlays(Canvas Canvas)
{
    local PlayerController PC;

    Super.RenderOverlays(Canvas);

    if (IsInState('Lowered') || bBWThirdPersonCamera)
        return;

    if (Instigator == None || Instigator.Controller == None)
        return;

    PC = PlayerController(Instigator.Controller);

    if (PC == None)
        return;

    // Texture scope: match the inherited scope overlay visibility.
    if (bScoped
        && ScopeTextureOverlay != None
        && KFScopeDetail == KF_TextureScope
        && PC.DesiredFOV == PlayerIronSightFOV
        && bAimingRifle)
    {
        DrawG5Targeting(Canvas);
    }

    // Preserve the existing laser rendering.
    DrawLaserSight(Canvas);
}

simulated function RenderTexture(ScriptedTexture Tex)
{
    local PlayerController PC;
    local vector CameraLocation, CameraX, CameraY, CameraZ;
    local rotator CameraRotation;
    local vector BeaconOffset;
    local float ViewX, ViewY, ViewZ;
    local float FocalLength, PortalFOV;
    local float ScreenX, ScreenY;
    local float Progress;
    local float BoxSize;
    local float ExpandProgress;
    local float TargetDistance;
    local float TimeRemaining;
    local int XL, YL;
    local Font ScopeFont;
    local Color DrawColor;
    local string StatusText, DistanceText, ModeText, TimerText;
    local KFMonster M;
    local bool bDrawTargetBox;
    local bool bDrawLiveTarget;

    Super.RenderTexture(Tex);

    if (Tex == None || Instigator == None || Instigator.Controller == None)
        return;

    if (!UsesModelScope() || !bAimingRifle || !bG5ScopeZoomFinished || bBWThirdPersonCamera)
        return;

    PC = PlayerController(Instigator.Controller);

    if (PC == None)
        return;

    if (CurrentWeaponMode != 2 && CurrentWeaponMode != 3)
        return;

    ScopeFont = class'HudBase'.static.LoadFontStatic(3);

    if (ScopeFont == None)
        return;

    CameraLocation = Instigator.Location + Instigator.EyePosition();
    CameraRotation = Instigator.GetViewRotation();

    GetAxes(CameraRotation, CameraX, CameraY, CameraZ);

    PortalFOV = ScopePortalFOV;

    if (ScopePortalFOVHigh > 0.0)
        PortalFOV = ScopePortalFOVHigh;

    FocalLength = (float(Tex.USize) * 0.5) / Tan(PortalFOV * 0.008726646);

    DrawColor.R = 255;
    DrawColor.G = 255;
    DrawColor.B = 255;
    DrawColor.A = 255;

    M = G5LockTarget;
    bDrawTargetBox = false;
    bDrawLiveTarget = false;

    //=============================================================
    // ACTIVE TARGET
    //=============================================================

    if (M != None && IsG5TargetValid(M))
    {
        BeaconOffset = M.Location - CameraLocation;

        ViewX = BeaconOffset dot CameraX;
        ViewY = BeaconOffset dot CameraY;
        ViewZ = BeaconOffset dot CameraZ;

        if (ViewX > 0.0)
        {
            ScreenX = (Tex.USize * 0.5) + (ViewY * FocalLength / ViewX);
            ScreenY = (Tex.VSize * 0.5) - (ViewZ * FocalLength / ViewX);

            bDrawTargetBox = true;
            bDrawLiveTarget = true;

            if (bG5TargetLocked)
            {
                // Fully acquired: normal box size.
                BoxSize = 64.0;
                StatusText = "TARGET LOCKED";
            }
            else
            {
                // Acquisition: shrink from 96 to 64 over 3 seconds.
                Progress = FClamp(G5LockAcquireTime / 3.0, 0.0, 1.0);
                BoxSize = 96.0 - (32.0 * Progress);

                StatusText = "ACQUIRING TARGET";
            }
        }
    }
    //=============================================================
    // LOST TARGET EXPANSION
    //=============================================================

    else if (bG5LockVisualExpanding)
    {
        ExpandProgress = FClamp(
            (Level.TimeSeconds - G5LockVisualExpandStart) / 0.5,
            0.0,
            1.0
        );

        if (ExpandProgress >= 1.0)
        {
            bG5LockVisualExpanding = false;
        }
        else
        {
            BeaconOffset = G5LockVisualLocation - CameraLocation;

            ViewX = BeaconOffset dot CameraX;
            ViewY = BeaconOffset dot CameraY;
            ViewZ = BeaconOffset dot CameraZ;

            if (ViewX > 0.0)
            {
                ScreenX = (Tex.USize * 0.5) + (ViewY * FocalLength / ViewX);
                ScreenY = (Tex.VSize * 0.5) - (ViewZ * FocalLength / ViewX);

                // Expand from 64 to 96 over half a second.
                BoxSize = 64.0 + (32.0 * ExpandProgress);
                bDrawTargetBox = true;
            }
        }
    }

    //=============================================================
    // DRAW TARGET BOX
    //=============================================================

    if (bDrawTargetBox)
    {
        if (bG5TargetLocked || bG5LockVisualExpanding)
        {
            if (G5LockboxTexture != None)
            {
                Tex.DrawTile(
                    ScreenX - BoxSize * 0.5,
                    ScreenY - BoxSize * 0.5,
                    BoxSize,
                    BoxSize,
                    0,
                    0,
                    G5LockboxTexture.USize,
                    G5LockboxTexture.VSize,
                    G5LockboxTexture,
                    DrawColor
                );
            }
        }
        else if (G5TargetboxTexture != None)
        {
            Tex.DrawTile(
                ScreenX - BoxSize * 0.5,
                ScreenY - BoxSize * 0.5,
                BoxSize,
                BoxSize,
                0,
                0,
                G5TargetboxTexture.USize,
                G5TargetboxTexture.VSize,
                G5TargetboxTexture,
                DrawColor
            );
        }
    }

    //=============================================================
    // TARGET INFORMATION
    //=============================================================

    if (bDrawLiveTarget)
    {
        Tex.TextSize(StatusText, ScopeFont, XL, YL);

        Tex.DrawText(
            ScreenX - (XL * 0.5),
            ScreenY + 42,
            StatusText,
            ScopeFont,
            DrawColor
        );

        TargetDistance = VSize(M.Location - Instigator.Location) / 44.0;
        DistanceText = string(int(TargetDistance)) $ "m";

        Tex.TextSize(DistanceText, ScopeFont, XL, YL);

        Tex.DrawText(
            ScreenX - (XL * 0.5),
            ScreenY + 42 + YL,
            DistanceText,
            ScopeFont,
            DrawColor
        );

        if (bG5TargetLocked)
        {
            TimeRemaining = FMax(0.0, G5LockWindowEnd - Level.TimeSeconds);
            TimerText = string(int(TimeRemaining + 0.99)) $ "s";

            Tex.TextSize(TimerText, ScopeFont, XL, YL);

            Tex.DrawText(
                ScreenX - (XL * 0.5),
                ScreenY - 48,
                TimerText,
                ScopeFont,
                DrawColor
            );
        }
    }

    //=============================================================
    // TARGETING MODE
    //=============================================================

    if (CurrentWeaponMode == 2)
        ModeText = "HIGH VALUE";
    else
        ModeText = "PROXIMITY";

    Tex.TextSize(ModeText, ScopeFont, XL, YL);

    Tex.DrawText(
        Tex.USize * 0.5 - (XL * 0.5),
        Tex.VSize * 0.85,
        ModeText,
        ScopeFont,
        DrawColor
    );
}

simulated function Notify_G5HatchOpen()
{
	if (Level.NetMode == NM_DedicatedServer)
		return;
	class'BUtil'.static.PlayFullSound(self, HatchSound);
	Weapon_G5Bazooka_PrimaryFire(FireMode[0]).FlashHatchSmoke();
}

simulated function Notify_G5HideRocket()
{
    if (Level.NetMode == NM_DedicatedServer)
        return;

    SetBoneScale(0, 0.0, 'Rocket');
}

simulated function PlayShovelReloadStartAnimation()
{
    bG5EmptyReloadLoopPlayed = false;

    if (Level.NetMode != NM_DedicatedServer)
        SetBoneScale(0, 1.0, 'Rocket');

    Super.PlayShovelReloadStartAnimation();
}

simulated function name GetShovelReloadLoopAnimation()
{
    if (bShovelReloadEmptyStart && ShovelReloadMode == 0 &&
        bG5EmptyReloadLoopPlayed &&
        ShovelReloadLoopAnimation != '' &&
        HasAnim(ShovelReloadLoopAnimation))
        return ShovelReloadLoopAnimation;

    return Super.GetShovelReloadLoopAnimation();
}

simulated function PlayShovelReloadLoopAnimation()
{
    local name AnimName;

    AnimName = GetShovelReloadLoopAnimation();

    Super.PlayShovelReloadLoopAnimation();

    if (bShovelReloadEmptyStart && ShovelReloadMode == 0 &&
        AnimName == ShovelReloadEmptyLoopAnimation)
        bG5EmptyReloadLoopPlayed = true;
}

simulated function ClientPlayShovelReloadAnimation(name AnimName, bool bEmptyStart, int NormalCapacity, byte ReloadMode)
{
    Super.ClientPlayShovelReloadAnimation(AnimName, bEmptyStart, NormalCapacity, ReloadMode);

    if (AnimName == ShovelReloadStartAnimation ||
        AnimName == ShovelReloadEmptyStartAnimation)
        bG5EmptyReloadLoopPlayed = false;
    else if (AnimName == ShovelReloadEmptyLoopAnimation)
        bG5EmptyReloadLoopPlayed = true;
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame;
    local float Rate;
    local int ShovelReloadTargetCapacity;
	
	if (Channel == 0 && bG5CockLocked)
    {
        GetAnimParams(0, AnimName, Frame, Rate);

        if (AnimName == 'Cock')
            bG5CockLocked = false;
    }

    if (Channel == 0 && bShovelReload && bG5EmptyReloadLoopPlayed)
    {
        GetAnimParams(0, AnimName, Frame, Rate);

        if (AnimName == ShovelReloadEmptyLoopAnimation)
        {
            ShovelReloadTargetCapacity = MagCapacity;

            if (ShovelReloadMode == 0 && bShovelReloadEmptyStart)
                ShovelReloadTargetCapacity = ShovelReloadNormalCapacity;

            if (bShovelReloadEndRequested ||
                (ShovelReloadMode == 0 && MagAmmoRemaining >= ShovelReloadTargetCapacity))
            {
                bShovelReloadEndRequested = false;
                bShovelReloadLooping = false;
                PlayShovelReloadEndAnimation();
            }
            else
                PlayShovelReloadLoopAnimation();

            return;
        }
    }

    Super.AnimEnd(Channel);
}

simulated function PlayShovelReloadEndAnimation()
{
    Super.PlayShovelReloadEndAnimation();

    if (Level.NetMode != NM_DedicatedServer)
    {
        if (MagAmmoRemaining > 1)
            SetBoneScale(0, 1.0, 'Rocket');
        else
            SetBoneScale(0, 0.0, 'Rocket');
    }
}

simulated function Notify_ShellInSmall()
{
    local name AnimName;
    local float Frame;
    local float Rate;

    GetAnimParams(0, AnimName, Frame, Rate);

    if (AnimName == ShovelReloadEmptyLoopAnimation)
        class'BUtil'.static.PlayFullSound(self, EmptyLoopLoadSound, true);
    else
        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);

    HandleShovelShellIn(1);
}

simulated function bool IsActionLocked()
{
    return bG5RocketNeedsCock ||
           bG5CockLocked ||
           Super.IsActionLocked();
}

simulated function CheckLaserBattery()
{
    local bool bWasLaserOn;

    bWasLaserOn = bLaserOn;

    Super.CheckLaserBattery();

    if (bWasLaserOn && !bLaserOn && bG5RocketNeedsCock)
    {
        if (Role == ROLE_Authority)
        {
            StartG5Cock();

            if (Instigator != None && !Instigator.IsLocallyControlled())
                ClientStartG5Cock();
        }
    }
}

simulated function RequestLaserToggle()
{
    if (bAimingRifle || bG5RocketNeedsCock || bG5CockLocked)
        return;

    Super.RequestLaserToggle();
}

simulated function ZoomIn(bool bAnimateTransition)
{
    local bool bWasAiming;

    if (bG5RocketNeedsCock || bG5CockLocked)
        return;

    bWasAiming = bAimingRifle;

    Super.ZoomIn(bAnimateTransition);

    if (!bWasAiming && bAimingRifle)
    {
        bG5ScopeZoomFinished = false;
		bG5LaserWasOn = bLaserOn;

        if (bG5LaserWasOn)
            ServerSetLaserOff();

        if (Role == ROLE_Authority)
            ServerSetG5ScopeFireModes(true);
        else
            ServerSetG5ScopeFireModes(true);
    }
}

simulated function ZoomOut(bool bAnimateTransition)
{
    local bool bWasAiming;

    if (bG5CockLocked)
        return;

    bWasAiming = bAimingRifle;

    bG5LaserWasOn = false;

    Super.ZoomOut(bAnimateTransition);

    if (bWasAiming && !bAimingRifle)
	{
		bG5ScopeZoomFinished = false;
        ServerSetG5ScopeFireModes(false);
	}
}

simulated function OnZoomInFinished()
{
    Super.OnZoomInFinished();

    bG5ScopeZoomFinished = true;
}

function ServerSetG5ScopeFireModes(bool bScoped)
{
    local byte NewMode;

    if (WeaponModes.Length < 4)
        return;

    // Update mode availability.
    WeaponModes[1].bUnavailable = bScoped;
    WeaponModes[2].bUnavailable = !bScoped;
    WeaponModes[3].bUnavailable = !bScoped;

    // Entering scope: Mortar becomes High Value.
    if (bScoped && CurrentWeaponMode == 1)
        NewMode = 2;

    // Leaving scope: Priority modes become Mortar.
    else if (!bScoped &&
        (CurrentWeaponMode == 2 || CurrentWeaponMode == 3))
        NewMode = 1;
    else
        return;

    // Change mode without saving it as a preference.
    CommonSwitchWeaponMode(NewMode);
    ClientSwitchWeaponMode(NewMode);

    NetUpdateTime = Level.TimeSeconds - 1;
}

simulated function bool IsWeaponModeMemoryEligible(byte ModeNum)
{
    // Scope-only priority modes are never saved.
    if (ModeNum == 2 || ModeNum == 3)
        return false;

    return Super.IsWeaponModeMemoryEligible(ModeNum);
}

function ServerToggleLaser()
{
    if (bG5RocketNeedsCock || bG5CockLocked)
        return;

    Super.ServerToggleLaser();
}

simulated function StartG5Cock()
{
    if (!bG5RocketNeedsCock || bG5CockLocked)
        return;

    bG5RocketNeedsCock = false;
    CurrentRocket = None;

    bG5CockLocked = true;
    PlayAnim('Cock', 1.0, 0.0);
}

function SetCurrentRocket(Projectile P)
{
    CurrentRocket = P;

    bG5RocketNeedsCock =
        bLaserOn &&
        Weapon_G5Bazooka_SeekerRocket(P) != None &&
        MagAmmoRemaining == 1;

    if (Weapon_G5Bazooka_Rocket(P) != None)
        Weapon_G5Bazooka_Rocket(P).OnDie = RocketDie;

    if (Role == ROLE_Authority &&
        Instigator != None &&
        !Instigator.IsLocallyControlled())
        ClientSetCurrentRocket(P);
}

function ClientSetCurrentRocket(Projectile P)
{
    CurrentRocket = P;

    bG5RocketNeedsCock =
        bLaserOn &&
        Weapon_G5Bazooka_SeekerRocket(P) != None &&
        MagAmmoRemaining == 1;

    if (Weapon_G5Bazooka_Rocket(P) != None)
        Weapon_G5Bazooka_Rocket(P).OnDie = RocketDie;
}

function ServerSetRocketTarget(vector Loc)
{
    TargetLocation = Loc;

    if (CurrentRocket != None && !CurrentRocket.bDeleteMe)
    {
        if (Weapon_G5Bazooka_SeekerRocket(CurrentRocket) != None)
            Weapon_G5Bazooka_SeekerRocket(CurrentRocket).SetTargetLocation(Loc);
    }
}

simulated function RocketDie(Actor Rocket)
{
    if (Rocket != CurrentRocket)
        return;

    StartG5Cock();
}

function ClientRocketDie(Actor Rocket)
{
    if (Level.NetMode == NM_Client)
        RocketDie(Rocket);
}

simulated function ClientStartG5Cock()
{
    if (Level.NetMode == NM_Client)
        StartG5Cock();
}

simulated function bool StartFire(int Mode)
{
    if (bG5RocketNeedsCock || bG5CockLocked)
        return false;

    return Super.StartFire(Mode);
}

simulated function bool PutDown()
{
    local bool bPutDown;

    if (bG5CockLocked)
        return false;

    bPutDown = Super.PutDown();

    if (bPutDown)
    {
        bG5RocketNeedsCock = false;
        CurrentRocket = None;
    }

    return bPutDown;
}

exec function ReloadMeNow()
{
    if (bG5RocketNeedsCock || bG5CockLocked)
        return;

    Super.ReloadMeNow();
}

exec function ReloadAlt()
{
    if (bG5RocketNeedsCock || bG5CockLocked)
        return;

    Super.ReloadAlt();
}

function ServerReloadAlt()
{
    if (bG5RocketNeedsCock || bG5CockLocked)
        return;

    Super.ServerReloadAlt();
}

function bool IsG5TargetValid(KFMonster M)
{
    local Vector ViewLocation;
    local Vector TargetDirection;
    local Rotator ViewRotation;
    local float TargetDot;
    local float FOVDot;
    local float TargetDistance;

    if (M == None || M.bDeleteMe || M.Health <= 0)
        return false;

    // Ignore cloaked Zeds unless they have been revealed.
    if (M.Cloaked() && !M.bSpotted && !M.bZapped)
        return false;

    if (M.Controller == None || M.bHidden)
        return false;

    if (Instigator == None || Instigator.Controller == None)
        return false;

    if (M == Instigator)
        return false;

    ViewLocation = Instigator.Location + Instigator.EyePosition();
    ViewRotation = Instigator.GetViewRotation();

    TargetDirection = Normal(M.Location - ViewLocation);
    TargetDot = TargetDirection dot Vector(ViewRotation);

    FOVDot = Cos(ScopePortalFOV * PI / 360);

    if (TargetDot < FOVDot)
        return false;

    TargetDistance = VSize(M.Location - ViewLocation);

    if (FastTrace(M.Location, ViewLocation) == false)
        return false;

    return true;
}

function KFMonster FindG5LockTarget()
{
    local KFMonster M;
    local KFMonster BestTarget;
    local float BestValue;
    local float TargetValue;

    if (CurrentWeaponMode != 2 && CurrentWeaponMode != 3)
        return None;

    if (CurrentWeaponMode == 2)
        BestValue = -1;
    else
        BestValue = 999999999;

    foreach DynamicActors(class'KFMonster', M)
    {
        if (!IsG5TargetValid(M))
            continue;

        if (CurrentWeaponMode == 2)
            TargetValue = M.Health;
        else
            TargetValue = VSize(M.Location - Instigator.Location);

        if (BestTarget == None ||
            (CurrentWeaponMode == 2 && TargetValue > BestValue) ||
            (CurrentWeaponMode == 3 && TargetValue < BestValue))
        {
            BestTarget = M;
            BestValue = TargetValue;
        }
    }

    return BestTarget;
}

function ResetG5TargetLock(bool bStartCooldown)
{
    if (bG5TargetLocked)
    {
        class'BUtil'.static.PlayFullSound(self, LockOffSound);

        if (G5LockTarget != None)
        {
            G5LockVisualLocation = G5LockTarget.Location;
            G5LockVisualExpandStart = Level.TimeSeconds;
            bG5LockVisualExpanding = true;
        }
    }

    G5LockTarget = None;
    G5LockAcquireTime = 0;
    G5LockWindowEnd = 0;
    bG5TargetLocked = false;

    if (bStartCooldown)
        G5LockCooldownEnd = Level.TimeSeconds + 2.0;
}

function WeaponTick(float DT)
{
    local KFMonster NewTarget;

    Super.WeaponTick(DT);

    if (Role != ROLE_Authority)
        return;

    // Rocket and standard Mortar modes never acquire targets.
    if (CurrentWeaponMode != 2 && CurrentWeaponMode != 3)
    {
        if (bG5TargetingEnabled || G5LockTarget != None)
            ResetG5TargetLock(true);

        bG5TargetingEnabled = false;
        return;
    }

    // Targeting is only active while scoped.
    if (!bAimingRifle)
    {
        if (bG5TargetingEnabled || G5LockTarget != None)
            ResetG5TargetLock(true);

        bG5TargetingEnabled = false;
        return;
    }

    if (!bG5TargetingEnabled)
    {
        bG5TargetingEnabled = true;
        G5LockCooldownEnd = Level.TimeSeconds;
    }

    if (Level.TimeSeconds < G5LockCooldownEnd)
        return;

    // Already locked: retain the target until fired or lock expires.
    if (bG5TargetLocked)
    {
        if (!IsG5TargetValid(G5LockTarget) ||
            Level.TimeSeconds >= G5LockWindowEnd)
        {
            ResetG5TargetLock(true);
        }

        return;
    }

    // If acquisition has already started, retain that candidate.
    if (G5LockTarget != None)
    {
        if (!IsG5TargetValid(G5LockTarget))
        {
            ResetG5TargetLock(true);
            return;
        }
    }
    else
    {
        // Only select a new target when no acquisition is underway.
        NewTarget = FindG5LockTarget();

        if (NewTarget == None)
            return;

        G5LockTarget = NewTarget;
        G5LockAcquireTime = 0;
    }

    // Continue acquiring the same target.
    G5LockAcquireTime += DT;

    if (G5LockAcquireTime >= 3.0)
    {
        bG5TargetLocked = true;
        G5LockWindowEnd = Level.TimeSeconds + 2.0;

        class'BUtil'.static.PlayFullSound(self, LockOnSound);
    }
}

simulated function CommonSwitchWeaponMode(byte NewMode)
{
    local byte OldMode;

    OldMode = CurrentWeaponMode;

    Super.CommonSwitchWeaponMode(NewMode);

    if (NewMode != OldMode)
    {
        if (Role == ROLE_Authority)
        {
            ResetG5TargetLock(true);

            bG5TargetingEnabled =
                (NewMode == 2 || NewMode == 3) && bAimingRifle;
        }
    }
}

simulated function DrawG5Targeting(Canvas Canvas)
{
    local Vector TargetScreen;
    local Vector ViewLocation;
    local float ScaleFactor;
    local float Progress;
    local float BoxSize;
    local float BracketSize;
    local float BracketOffset;
    local float ExpandProgress;
    local float XL;
    local float YL;
    local float Distance;
    local float TimeRemaining;
    local string StatusText;
    local string DistanceText;
    local bool bDrawTargetBox;
    local bool bDrawLiveTarget;

    if (Instigator == None || Instigator.Controller == None)
        return;

    if (!bAimingRifle)
        return;

    if (CurrentWeaponMode != 2 && CurrentWeaponMode != 3)
        return;

    ScaleFactor = Canvas.ClipY / 1200.0;

    ViewLocation = Instigator.Location + Instigator.EyePosition();

    TargetScreen.X = Canvas.ClipX * 0.5;
    TargetScreen.Y = Canvas.ClipY * 0.5;

    bDrawTargetBox = false;
    bDrawLiveTarget = false;

    //=============================================================
    // ACTIVE TARGET
    //=============================================================

    if (G5LockTarget != None && !G5LockTarget.bDeleteMe)
    {
        TargetScreen = Canvas.WorldToScreen(G5LockTarget.Location);

        Distance = VSize(G5LockTarget.Location - ViewLocation) / 50.0;
        DistanceText = "DISTANCE: " $ int(Distance) $ "m";

        bDrawTargetBox = true;
        bDrawLiveTarget = true;

        if (bG5TargetLocked)
        {
            // Fully acquired: normal box size.
            BoxSize = 64.0;
            StatusText = "LOCKED";
        }
        else
        {
            // Acquisition: shrink from 96 to 64 over 3 seconds.
            Progress = FClamp(G5LockAcquireTime / 3.0, 0.0, 1.0);

            BoxSize = 96.0 - (32.0 * Progress);

            StatusText = "ACQUIRING TARGET LOCK...";
        }
    }

    //=============================================================
    // LOST TARGET EXPANSION
    //=============================================================

    else if (bG5LockVisualExpanding)
    {
        ExpandProgress = FClamp(
            (Level.TimeSeconds - G5LockVisualExpandStart) / 0.5,
            0.0,
            1.0
        );

        if (ExpandProgress >= 1.0)
        {
            bG5LockVisualExpanding = false;
        }
        else
        {
            TargetScreen = Canvas.WorldToScreen(G5LockVisualLocation);

            BoxSize = 64.0 + (32.0 * ExpandProgress);

            bDrawTargetBox = true;
        }
    }

    //=============================================================
    // DRAW TARGET BOX
    //=============================================================

    if (bDrawTargetBox)
    {
        Canvas.SetDrawColor(75, 255, 0, 255);

        if (bG5TargetLocked)
        {
            // Fully locked target.
            Canvas.SetPos(
                TargetScreen.X - BoxSize * ScaleFactor * 0.5,
                TargetScreen.Y - BoxSize * ScaleFactor * 0.5
            );

            Canvas.DrawTile(
                G5TargetboxTexture,
                BoxSize * ScaleFactor,
                BoxSize * ScaleFactor,
                0, 0, 128, 128
            );
        }
        else
        {
            // Four animated corner brackets.
            BracketSize = 32.0 * ScaleFactor;
            BracketOffset = (BoxSize * 0.5 - 32.0) * ScaleFactor;

            // Upper left.
            Canvas.SetPos(
                TargetScreen.X - BracketOffset - BracketSize,
                TargetScreen.Y - BracketOffset - BracketSize
            );

            Canvas.DrawTile(
                G5LockboxTexture,
                BracketSize,
                BracketSize,
                0, 0, 64, 64
            );

            // Lower left.
            Canvas.SetPos(
                TargetScreen.X - BracketOffset - BracketSize,
                TargetScreen.Y + BracketOffset
            );

            Canvas.DrawTile(
                G5LockboxTexture,
                BracketSize,
                BracketSize,
                0, 64, 64, 64
            );

            // Upper right.
            Canvas.SetPos(
                TargetScreen.X + BracketOffset,
                TargetScreen.Y - BracketOffset - BracketSize
            );

            Canvas.DrawTile(
                G5LockboxTexture,
                BracketSize,
                BracketSize,
                64, 0, 64, 64
            );

            // Lower right.
            Canvas.SetPos(
                TargetScreen.X + BracketOffset,
                TargetScreen.Y + BracketOffset
            );

            Canvas.DrawTile(
                G5LockboxTexture,
                BracketSize,
                BracketSize,
                64, 64, 64, 64
            );
        }
    }

    //=============================================================
    // TARGET INFORMATION
    //=============================================================

    if (bDrawLiveTarget)
    {
        Canvas.SetDrawColor(75, 255, 0, 255);

        Canvas.StrLen(StatusText, XL, YL);

        Canvas.DrawTextJustified(
            StatusText,
            1,
            (Canvas.ClipX - XL) * 0.5,
            Canvas.ClipY * 0.5 - 160 * ScaleFactor - YL * 0.5,
            (Canvas.ClipX + XL) * 0.5,
            Canvas.ClipY * 0.5 - 160 * ScaleFactor + YL * 0.5
        );

        Canvas.StrLen(DistanceText, XL, YL);

        Canvas.DrawTextJustified(
            DistanceText,
            1,
            (Canvas.ClipX - XL) * 0.5,
            Canvas.ClipY * 0.5 + 180 * ScaleFactor - YL * 0.5,
            (Canvas.ClipX + XL) * 0.5,
            Canvas.ClipY * 0.5 + 180 * ScaleFactor + YL * 0.5
        );

        // Lock window countdown.
        if (bG5TargetLocked)
        {
            TimeRemaining = FMax(
                0.0,
                G5LockWindowEnd - Level.TimeSeconds
            );

            StatusText = "FIRE: " $ int(TimeRemaining + 0.99);

            Canvas.StrLen(StatusText, XL, YL);

            Canvas.DrawTextJustified(
                StatusText,
                1,
                (Canvas.ClipX - XL) * 0.5,
                Canvas.ClipY * 0.5 + 220 * ScaleFactor - YL * 0.5,
                (Canvas.ClipX + XL) * 0.5,
                Canvas.ClipY * 0.5 + 220 * ScaleFactor + YL * 0.5
            );
        }
    }
    else if (!bG5LockVisualExpanding)
    {
        DistanceText = "DISTANCE: N/A";
        StatusText = "SEARCHING FOR TARGET";
    }

    //=============================================================
    // TARGETING MODE
    //=============================================================

    if (CurrentWeaponMode == 2)
        StatusText = "HIGH VALUE TARGETING";
    else
        StatusText = "PROXIMITY TARGETING";

    Canvas.SetDrawColor(75, 255, 0, 255);

    Canvas.StrLen(StatusText, XL, YL);

    Canvas.DrawTextJustified(
        StatusText,
        1,
        (Canvas.ClipX - XL) * 0.5,
        Canvas.ClipY * 0.5 - 200 * ScaleFactor - YL * 0.5,
        (Canvas.ClipX + XL) * 0.5,
        Canvas.ClipY * 0.5 - 200 * ScaleFactor + YL * 0.5
    );
}

simulated function Destroyed()
{
    if (Laser != None)
        Laser.Destroy();

    KillLaserDot();

    Super.Destroyed();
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
    LaserBatteryClass=class'Weapon_G5Bazooka_LaserBattery'
	LaserOnSound=Sound'BWKF_WD001_M806_SN.M806.M806LSight'
    LaserOffSound=Sound'BWKF_WD001_M806_SN.M806.M806LSight'
	HatchSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Lever',Volume=1.000000,Radius=24.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
	EmptyLoopLoadSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-LoadHatch',Volume=1.000000,Radius=24.000000,Slot=SLOT_Misc,Pitch=1.000000,bAtten=True)
	
	LockOnSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-TargetOn',Volume=0.500000,Pitch=1.000000)
	LockOffSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-TargetOff',Volume=0.500000,Pitch=1.000000)
	G5TargetboxTexture=Texture'BWKF_WD002_G5B_T.Scope.G5Targetbox'
	G5LockboxTexture=Texture'BWKF_WD002_G5B_T.Scope.G5LockBox'
	
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_G5Bazooka_PrimaryFire'
    FireModeClass(1)=Class'BW_WD002_KF.Weapon_G5Bazooka_SecondaryFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_G5Bazooka_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_G5Bazooka_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_G5Bazooka_Attachment'

    WeaponReloadAnim=HAMR_BW_Reload
    ItemName="G5 Missile Launcher"
    Description="Based on the original design by the legendary maniac Pirate, Var Dehidra, the G5 has undergone many alterations to become what it is today. The original bandit version was constructed by Var Dehidra to blast open armored cash transportation vehicles. Its name is derived from one of Dehidra's favourite targets, the G5 CTV 4x. It is now a very deadly weapon, used to destroy everything from tanks and structures to Skrith hordes and aircraft. The bombardement attack is a recent addition, replacing the original, primitive heat seeking function that caused it to target CTVs or backfire on the pirates' own craft, provided mainly for use in outdoor environments to destroy all manner of moving targets. The latest model also features a laser-painter device, allowing the user to guide the rocket wherever they wish."
	
    MagCapacity=2

    Mesh=Mesh'BWKF_WD002_G5B_A.G5B_FP_Mesh'
    bShovelLoadPrimary=True

    WeaponModes(0)=(ModeName="Rocket",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(1)=(ModeName="Mortar",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(2)=(ModeName="Mortar Priority: High Value",ModeID="WM_PriorityOne",Value=1.000000,bUnavailable=True)
    WeaponModes(3)=(ModeName="Mortar Priority: Proximity",ModeID="WM_PriorityTwo",Value=1.000000,bUnavailable=True)

    bShowAmmoAsRounds=True
	bHasLaser=True
	LaserToggleAnim="LightOnOff"

    CurrentWeaponMode=0

    Priority=9
    InventoryGroup=4
    GroupOffset=4
    Weight=9.000000
    bModeZeroCanDryFire=True

    PlayerIronSightFOV=35
    ZoomTime=0.45
    FastZoomOutTime=0.35
    bHasAimingMode=True
	PutDownTime=0.600000

    ShovelReloadStartAnimation=ReloadStart
    ShovelReloadEmptyStartAnimation=ReloadStartEmpty
    ShovelReloadEmptyLoopAnimation=ReloadLoopEmpty
    ShovelReloadLoopAnimation=ReloadLoop
    ShovelReloadEndAnimation=ReloadFinish
    bShovelLoadEmptyStart=True
	bShovelLoadEmptyLoop=True

    HudImage=Texture'BWKF_WD002_G5B_T.Icons.MedIcon_G5_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_G5B_T.Icons.MedIcon_G5_Selected'
    TraderInfoTexture=Texture'BWKF_WD002_G5B_T.Icons.MedIcon_G5'
	
	AmmoIcon=Texture'BWKF_WD002_G5B_T.Icons.Hud_G5Rocket'

    DrawScale=0.300000
    PlayerViewOffset=(X=10.000000,Y=8.000000,Z=-2.000000)
    SelectSoundRef="BWKF_WD002_G5B_SN.G5.G5-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)

    WeaponInertiaADSScale=0.01
    BobDamping=0.5

    ClipInSound=(Sound=Sound'BWKF_WD002_G5B_SN.G5.G5-Load')

    bScoped=True
    ScopeTextureOverlay=Texture'BWKF_WD002_G5B_T.Scope.G5ScopeView'
    ScopeMaskMaterial=Texture'BWKF_WD002_G5B_T.Scope.G5ScopeViewRender'
    ScopeFallbackMaterial=Combiner'KF_Weapons_Trip_T.CBLens_cmb'
    ScopeLensMaterialID=2
    ScopePortalFOV=15.0
    ScopePortalFOVHigh=15.0
	
	bIsTier2Weapon=True
}