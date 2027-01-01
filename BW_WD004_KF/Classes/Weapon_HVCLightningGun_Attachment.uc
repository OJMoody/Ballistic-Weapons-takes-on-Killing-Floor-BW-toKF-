class Weapon_HVCLightningGun_Attachment extends BallisticAttachment;

//=============================================================================
// LIGHTNING TRACKING
//=============================================================================

var Weapon_HVCLightningGun_TrackingZap TargetZap;
var Weapon_HVCLightningGun_FreeZap FreeZap;
var byte FreeZapCount;
var byte FreeZapCountOld;

var Actor ZapTargets[6];
var vector ZapLures[3];

var byte TargZapCount;
var byte TargZapCountOld;
var byte KillZapCount;
var byte KillZapCountOld;

var array<Actor> OldTargets;
var array<vector> OldLures;

var Actor Arc1;
var Actor Arc2;
var Actor Arc3;

var byte ChargePower;
var class<BCImpactManager> ImpactManagerAlt;
var() class<Actor> mMuzFlashAltClass;
var class<Actor> CurrentMuzFlashClass;
var Actor Pack;

var Sound DischargeSound;
var bool bDischarge;
var bool bDischargeOld;


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (Role == ROLE_Authority && bNetDirty)
        ZapTargets, ZapLures, TargZapCount, KillZapCount, FreeZapCount, ChargePower, bDischarge;
}


//=============================================================================
// NETWORK UPDATES
//=============================================================================

simulated function PostNetBeginPlay()
{
    Super.PostNetBeginPlay();
	
	// Create and attach the backpack to the player's spine.
    if (Pack == None)
    {
        Pack = Spawn(class'BW_WD004_KF.Weapon_HVCLightningGun_BackPack', self);

        if (Pack != None && Instigator != None)
        {
            Instigator.AttachToBone(Pack, 'Spine');
            Pack.SetBoneScale(0, 0.0001, 'Bone03');
        }
    }

    if (Level.DetailMode > DM_High)
    {
        if (Arc1 == None)
            class'BUtil'.static.InitMuzzleFlash(
                Arc1,
                class'BW_WD004_KF.Weapon_HVCLightningGun_SideArc',
                DrawScale,
                self,
                'Arc1'
            );

        if (Arc2 == None)
            class'BUtil'.static.InitMuzzleFlash(
                Arc2,
                class'BW_WD004_KF.Weapon_HVCLightningGun_TopArc',
                DrawScale,
                self,
                'Arc2'
            );

        if (Arc3 == None)
            class'BUtil'.static.InitMuzzleFlash(
                Arc3,
                class'BW_WD004_KF.Weapon_HVCLightningGun_TopArc',
                DrawScale,
                self,
                'Arc3'
            );
    }
}

simulated event PostNetReceive()
{
    if (TargZapCount != TargZapCountOld)
    {
        TargZapCountOld = TargZapCount;
        ClientReceiveTargets();
    }

    if (KillZapCount != KillZapCountOld)
    {
        KillZapCountOld = KillZapCount;
        KillZap();
    }

	if (FreeZapCount != FreeZapCountOld)
    {
        FreeZapCountOld = FreeZapCount;
        ClientSetFreeZap();
    }

	if (bDischarge != bDischargeOld)
    {
        bDischargeOld = bDischarge;
        DoWaterDischarge();
    }

    Super.PostNetReceive();
}

simulated function DoWaterDischarge()
{
    if (Role == ROLE_Authority)
        bDischarge = !bDischarge;

    if (Level.NetMode == NM_DedicatedServer || Instigator == None)
        return;

    Spawn(
        class'BW_WD004_KF.Weapon_HVCLightningGun_DischargeIE',
        Instigator,
        ,
        Instigator.Location
    );

    Instigator.PlaySound(DischargeSound, SLOT_None, 1.8, , 192, 1.0, false);
}

simulated function SetOverlayMaterial(Material Mat, float Time, bool bOverride)
{
    Super.SetOverlayMaterial(Mat, Time, bOverride);

    if (Pack != None)
        Pack.SetOverlayMaterial(Mat, Time, bOverride);
}

simulated function Hide(bool NewbHidden)
{
    Super.Hide(NewbHidden);

    if (Pack != None)
        Pack.bHidden = NewbHidden;
}

simulated function DoFlashEmitter()
{
    if (mMuzFlash3rd != None)
    {
        mMuzFlash3rd.Kill();
        mMuzFlash3rd = None;
    }

    if (FiringMode == 1)
        mMuzFlash3rd = Spawn(class'Weapon_HVCLightningGun_AltFlashEmitter');
    else
        mMuzFlash3rd = Spawn(class'Weapon_HVCLightningGun_FlashEmitter');

    if (mMuzFlash3rd == None)
        return;

    AttachToBone(mMuzFlash3rd, 'tip');

    if (mMuzFlashScale != 1.0 && BallisticEmitter(mMuzFlash3rd) != None)
        BallisticEmitter(mMuzFlash3rd).ScaleEmitter(mMuzFlash3rd, mMuzFlashScale);

    mMuzFlash3rd.SpawnParticle(1);
}

simulated event ThirdPersonEffects()
{
    Super.ThirdPersonEffects();

    if (FlashCount <= 0 && mMuzFlash3rd != None)
    {
        mMuzFlash3rd.Kill();
        mMuzFlash3rd = None;
        CurrentMuzFlashClass = None;
    }
}

simulated function StopHVCFlash()
{
    if (mMuzFlash3rd != None)
    {
        mMuzFlash3rd.Kill();
        mMuzFlash3rd = None;
        CurrentMuzFlashClass = None;
    }
}

simulated function SetChargePower(float Damage)
{
    ChargePower = Clamp(int((Damage / 200.0) * 255.0), 0, 255);
}

simulated function ClientReceiveTargets()
{
    local int i;
    local array<Actor> Ts;
    local array<vector> Vs;

    for (i = 0; i < 6; i++)
    {
        if (ZapTargets[i] != None)
            Ts[Ts.Length] = ZapTargets[i];
    }

    for (i = 0; i < 3; i++)
    {
        if (ZapLures[i] != vect(0,0,0))
            Vs[Vs.Length] = ZapLures[i];
    }

    SetTargetZap(Ts, Vs);
}

simulated function ClientSetFreeZap()
{
    if (Level.NetMode == NM_DedicatedServer)
        return;

    KillTargetZap();

    if (FreeZap == None)
    {
        FreeZap = Spawn(
            class'Weapon_HVCLightningGun_FreeZap',
            Self
        );

        if (FreeZap != None)
            AttachToBone(FreeZap, 'tip');
    }

    UpdateFreeZap();
}

simulated function UpdateFreeZap()
{
    local vector End, X, Y, Z;

    if (FreeZap == None || Instigator == None)
        return;

    GetAxes(Instigator.GetViewRotation(), X, Y, Z);

    End = X * 1000;

    BeamEmitter(FreeZap.Emitters[0]).BeamEndPoints[0].Offset =
        class'BallisticEmitter'.static.VtoRV(End, End);

    BeamEmitter(FreeZap.Emitters[0]).BeamEndPoints[0].Offset.X.Min -=
        500 * Abs(X.Z);

    BeamEmitter(FreeZap.Emitters[0]).BeamEndPoints[0].Offset.X.Max +=
        500 * Abs(X.Z);

    BeamEmitter(FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Y.Min -=
        500 * Abs(X.X);

    BeamEmitter(FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Y.Max +=
        500 * Abs(X.X);

    BeamEmitter(FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Z.Min -=
        500 * (1 - Abs(X.Z));

    BeamEmitter(FreeZap.Emitters[0]).BeamEndPoints[0].Offset.Z.Max +=
        500 * (1 - Abs(X.Z));

    BeamEmitter(FreeZap.Emitters[2]).BeamEndPoints[0].Offset =
        class'BallisticEmitter'.static.VtoRV(
            End + vect(100,100,100),
            End - vect(100,100,100)
        );
}

simulated function SetFreeZap()
{
    if (Role == ROLE_Authority && Level.NetMode != NM_Standalone)
        FreeZapCount++;

    ClientSetFreeZap();
}


//=============================================================================
// ALT-FIRE TRACER AND IMPACT EFFECTS
//=============================================================================

simulated function SpawnRedTracer(byte Mode, Vector V)
{
    local float Dist;
    local Vector Start;
    local Weapon_HVCLightningGun_TraceEmitterRed Tracer;
    local Weapon_HVCLightningGun_TraceEmitterRedMiss MissTracer;

    if (Mode == 0 || Instigator == None)
        return;

    Start = GetTracerStart();

    if (VSize(V) < 2)
    {
        V = Instigator.Location + Instigator.EyePosition() + V * 1400;

        MissTracer = Spawn(
            class'BW_WD004_KF.Weapon_HVCLightningGun_TraceEmitterRedMiss',
            self,
            ,
            Start,
            Rotator(V - Start)
        );

        return;
    }

    Dist = VSize(V - Start);

    if (Dist > 25)
    {
        Tracer = Spawn(
            class'BW_WD004_KF.Weapon_HVCLightningGun_TraceEmitterRed',
            self,
            ,
            Start,
            Rotator(V - Start)
        );

        if (Tracer != None)
            Tracer.Initialize(Dist, float(ChargePower) / 255.0);
    }
}


//=============================================================================
// SERVER TARGET UPDATES
//=============================================================================

function ServerSendTargets(array<Actor> Ts, array<vector> Vs)
{
    local int i;

    // Update the replicated actor targets.
    for (i = 0; i < 6; i++)
    {
        if (i >= Ts.Length || Ts[i] == None)
            ZapTargets[i] = None;
        else
            ZapTargets[i] = Ts[i];
    }

    // Update the replicated wall-lure positions.
    for (i = 0; i < 3; i++)
    {
        if (i >= Vs.Length)
            ZapLures[i] = vect(0,0,0);
        else
            ZapLures[i] = Vs[i];
    }

    OldTargets = Ts;
    OldLures = Vs;

    TargZapCount++;
}


//=============================================================================
// TRACKING BEAM CONTROL
//=============================================================================

simulated function SetTargetZap(array<Actor> Ts, array<vector> Vs)
{
    KillFreeZap();
	
	// Replicate the target lists from the authority.
    if (Role == ROLE_Authority && Level.NetMode != NM_Standalone)
        ServerSendTargets(Ts, Vs);

    // Dedicated servers do not need visual effects.
    if (Level.NetMode == NM_DedicatedServer)
        return;

    // Create the tracking beam if necessary.
    if (TargetZap == None)
    {
        TargetZap = Spawn(
            class'Weapon_HVCLightningGun_TrackingZap',
            Self
        );

        if (TargetZap != None)
            AttachToBone(TargetZap, 'tip');
    }

    if (TargetZap != None)
    {
        TargetZap.SetTargets(Ts, Vs);
        TargetZap.UpdateTargets();
    }
}

simulated function KillFreeZap()
{
    if (FreeZap != None)
    {
        FreeZap.Kill();
        FreeZap = None;
    }
}


//=============================================================================
// BEAM TERMINATION
//=============================================================================

simulated function KillZap()
{
    if (Role == ROLE_Authority)
        KillZapCount++;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    KillTargetZap();
    KillFreeZap();
}

simulated function KillTargetZap()
{
    OldTargets.Length = 0;
    OldLures.Length = 0;

    if (TargetZap != None)
    {
        TargetZap.KillFlashes();
        TargetZap.Kill();
        TargetZap = None;
    }
}


//=============================================================================
// TRACKING BEAM UPDATE
//=============================================================================

simulated event Tick(float DT)
{
    Super.Tick(DT);
	
	UpdateFreeZap();

    if (TargetZap != None)
    {
        if (TargetZap.Base != Self)
        {
            AttachToBone(TargetZap, 'tip');
            TargetZap.bHidden = false;
        }

        TargetZap.UpdateTargets();
    }
}


//=============================================================================
// ALT-FIRE IMPACT EFFECT
//=============================================================================

simulated function ProcessThirdPersonHitEffects(optional BallisticAttachment TracerAttachment)
{
    local PlayerController PC;
    local BallisticWeapon BW;
    local BallisticInstantFire BIF;
    local Weapon_HVCLightningGun_RedLightningIE RedEffect;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    if (FiringMode != 0 && FiringMode != 1)
        return;

    // Only process new hit information once.
    if (OldSpawnHitCount == SpawnHitCount)
        return;

    OldSpawnHitCount = SpawnHitCount;

    GetHitInfo();

    PC = Level.GetLocalPlayerController();

    if (PC == None)
        return;

    PC = Level.GetLocalPlayerController();

    if (PC == None)
        return;

    if (mHitActor != None)
    {
        if (FiringMode == 1)
        {
            RedEffect = Spawn(
                class'BW_WD004_KF.Weapon_HVCLightningGun_RedLightningIE',
                ,
                ,
                mHitLocation,
                Rotator(-mHitNormal)
            );

            if (RedEffect != None)
                RedEffect.SetChargePower(float(ChargePower) / 255.0);
        }
        else if (BallisticHitEffectClass != None)
            Spawn(BallisticHitEffectClass,,, mHitLocation, Rotator(-mHitNormal));
    }

    CheckForSplash();

    // Secondary fire uses the custom red tracer.
    if (FiringMode == 1)
    {
        SpawnRedTracer(1, mHitLocation);
    }
    // Primary fire retains its normal first-person tracer.
    else if (Instigator != None && Instigator.IsLocallyControlled() && Instigator.IsFirstPerson())
    {
        BW = BallisticWeapon(Instigator.Weapon);

        if (BW != None)
            BIF = BW.GetBallisticFireMode(FiringMode);

        if (BIF != None)
            BIF.SpawnFirstPersonTracer(mHitLocation);
    }
    // Otherwise, use the selected third-person attachment.
    else if (TracerAttachment != None)
    {
        TracerAttachment.mHitLocation = mHitLocation;
        TracerAttachment.SpawnTracer();
    }
    else
        SpawnTracer();
}

//=============================================================================
// CLEANUP
//=============================================================================

simulated function Destroyed()
{
    if (TargetZap != None)
    {
        TargetZap.KillFlashes();
        TargetZap.Kill();
        TargetZap = None;
    }

    if (Arc1 != None)
        Arc1.Destroy();

    if (Arc2 != None)
        Arc2.Destroy();

    if (Arc3 != None)
        Arc3.Destroy();

    KillFreeZap();

    if (Pack != None)
    {
        Pack.Destroy();
        Pack = None;
    }

    Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Mesh=SkeletalMesh'BWKF_WD004_HVC9_A.HVCMk9_TP_Mesh'
    DrawScale=0.150000

    mMuzFlashClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_FlashEmitter'
	mMuzFlashAltClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_AltFlashEmitter'
    mMuzFlashScale=0.500000

    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000
	RelativeRotation=(Yaw=0)
	
	DischargeSound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-WaterDischarge'

    //=======================================================================
    // THIRD PERSON ANIMATIONS
    //=======================================================================

	MovementAnims(0)="JogF_M14"
	MovementAnims(1)="JogB_M14"
	MovementAnims(2)="JogL_M14"
	MovementAnims(3)="JogR_M14"
	TurnLeftAnim="TurnL_M14"
	TurnRightAnim="TurnR_M14"
	CrouchAnims(0)="CHWalkF_M14"
	CrouchAnims(1)="CHWalkB_M14"
	CrouchAnims(2)="CHWalkL_M14"
	CrouchAnims(3)="CHWalkR_M14"
	WalkAnims(0)="WalkF_M14"
	WalkAnims(1)="WalkB_M14"
	WalkAnims(2)="WalkL_M14"
	WalkAnims(3)="WalkR_M14"
	CrouchTurnRightAnim="CH_TurnR_M14"
	CrouchTurnLeftAnim="CH_TurnL_M14"
	IdleCrouchAnim="CHIdle_M14"
	IdleWeaponAnim="Idle_M14"
	IdleRestAnim="Idle_M14"
	IdleChatAnim="Idle_M14"
	IdleHeavyAnim="Idle_M14"
	IdleRifleAnim="Idle_M14"
	FireAnims(0)="Fire_M14"
	FireAnims(1)="Fire_M14"
	FireAnims(2)="Fire_M14"
	FireAnims(3)="Fire_M14"
	FireAltAnims(0)="Fire_M14"
	FireAltAnims(1)="Fire_M14"
	FireAltAnims(2)="Fire_M14"
	FireAltAnims(3)="Fire_M14"
	FireCrouchAnims(0)="CHFire_M14"
	FireCrouchAnims(1)="CHFire_M14"
	FireCrouchAnims(2)="CHFire_M14"
	FireCrouchAnims(3)="CHFire_M14"
	FireCrouchAltAnims(0)="CHFire_M14"
	FireCrouchAltAnims(1)="CHFire_M14"
	FireCrouchAltAnims(2)="CHFire_M14"
	FireCrouchAltAnims(3)="CHFire_M14"
	HitAnims(0)="HitF_M14"
	HitAnims(1)="HitB_M14"
	HitAnims(2)="HitL_M14"
	HitAnims(3)="HitR_M14"
	PostFireBlendStandAnim="Blend_M14"
	PostFireBlendCrouchAnim="CHBlend_M14"
}