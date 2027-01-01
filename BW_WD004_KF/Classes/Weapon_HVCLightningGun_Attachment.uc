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


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (Role == ROLE_Authority && bNetDirty)
        ZapTargets, ZapLures, TargZapCount, KillZapCount, FreeZapCount;
}


//=============================================================================
// NETWORK UPDATES
//=============================================================================

simulated function PostNetBeginPlay()
{
    Super.PostNetBeginPlay();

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

    Super.PostNetReceive();
}

simulated event ThirdPersonEffects()
{
    Super.ThirdPersonEffects();

    if (FlashCount <= 0 && mMuzFlash3rd != None)
    {
        mMuzFlash3rd.Kill();
        mMuzFlash3rd = None;
    }
}

simulated function StopHVCFlash()
{
    if (mMuzFlash3rd != None)
    {
        mMuzFlash3rd.Kill();
        mMuzFlash3rd = None;
    }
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
    mMuzFlashScale=0.500000

    SplashEffect=Class'BulletSplashEmitter'

    LightType=LT_Pulse
    LightRadius=0.000000
    CullDistance=5000.000000
	RelativeRotation=(Yaw=0)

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