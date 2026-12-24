//=============================================================================
// BallisticMeleeFire
//
// Fire class for charged swipe-type melee attacks.
//
// Based on Ballistic Weapons 2K4 BallisticMeleeFire,
// adapted for Killing Floor 1.
//=============================================================================
class BallisticMeleeFire extends BallisticInstantFire
    abstract;

var() float MeleeDamageMin;
var() float MeleeDamageMax;
var() array<Sound> MeleeHitSounds;
var() float MeleeHitVolume;
var() class<KFMeleeHitEffect> MeleeHitEffectClass;
var bool bMeleeStrikeAnimationPlayed;

var() name MeleeThirdPersonAnim;
var() name MeleePrepAnim;
var() name MeleeFireAnim;

var() bool bCanLunge;
var() float LungeSpeed;

//=============================================================================
// SWIPE DATA
//=============================================================================

struct SwipePoint
{
    var() int Weight;
    var() Rotator Offset;
    var() float Delay;
};

struct SwipeHit
{
	var() int Weight;
	var() Actor Victim;
	var() Vector HitLoc;
	var() Vector HitDir;
};

var() array<SwipePoint> SwipePoints;
var() int WallHitPoint;
var() int NumSwipePoints;

var array<SwipeHit> SwipeHits;

var() Vector TraceExtent;


//=============================================================================
// CHARGE
//=============================================================================

var() bool bHasPrep;

var float HoldStartTime;
var bool bMeleeHolding;

var() float MaxBonusHoldTime;
var() float ChargeDamageBonusFactor;


//=============================================================================
// MELEE FATIGUE
//=============================================================================

var() float FatiguePerStrike;


//=============================================================================
// BACKSTAB
//=============================================================================

var() bool bCanBackstab;
var() float FlankDamageMult;
var() float BackDamageMult;


//=============================================================================
// ALLOW FIRE
//=============================================================================

simulated function bool AllowFire()
{
	if (KFWeapon(Weapon) == none)
		return false;

	if (KFWeapon(Weapon).bIsReloading)
		return false;

	if (KFPawn(Instigator) != none)
	{
		if (KFPawn(Instigator).SecondaryItem != none)
			return false;

		if (KFPawn(Instigator).bThrowingNade)
			return false;
	}

	return true;
}


//=============================================================================
// MELEE RANGE
//=============================================================================

function float MaxRange()
{
	return default.TraceRange;
}


//=============================================================================
// DAMAGE FACTORS
//=============================================================================

function float GetDamageFactor(Actor Victim, Vector TraceStart, Vector HitLocation)
{
	local float DamageFactor;
	local float ChargeAlpha;
	local Vector TestDir;

	DamageFactor = 1.0;

	//-------------------------------------------------------------------------
	// Charge damage
	//-------------------------------------------------------------------------

	if (MaxBonusHoldTime > 0.0)
	{
		if (HoldTime > 0.0)
		{
			ChargeAlpha = FClamp(HoldTime / MaxBonusHoldTime, 0.0, 1.0);
			DamageFactor *= 1.0 + ChargeDamageBonusFactor * ChargeAlpha;
		}
		else if (HoldStartTime != 0.0)
		{
			ChargeAlpha = FClamp((Level.TimeSeconds - HoldStartTime) / MaxBonusHoldTime, 0.0, 1.0);
			DamageFactor *= 1.0 + ChargeDamageBonusFactor * ChargeAlpha;
			HoldStartTime = 0.0;
		}
	}

	//-------------------------------------------------------------------------
	// Backstab / flank
	//-------------------------------------------------------------------------

	if (bCanBackstab && Victim != none)
	{
		TestDir = Normal(HitLocation - TraceStart);
		TestDir.Z = 0.0;

		if (Vector(Victim.Rotation) Dot TestDir > 0.6)
		{
			DamageFactor *= BackDamageMult;
		}
		else if (Vector(Victim.Rotation) Dot TestDir > 0.25)
		{
			DamageFactor *= FlankDamageMult;
		}
	}

	return FMin(3.0, DamageFactor);
}


//=============================================================================
// FIRE EFFECT
//=============================================================================

function DoFireEffect()
{
	SwipeHits.Length = 0;
}

function ProcessSwipePoint(int PointIndex)
{
	local Vector StartTrace;
	local Rotator Aim;
	local Rotator PointAim;
	local KFPawn HitPawn;

	if (Instigator == none)
		return;

	if (PointIndex < 0 || PointIndex >= NumSwipePoints)
		return;

	StartTrace = Instigator.Location + Instigator.EyePosition();
	Aim = AdjustAim(StartTrace, AimError);

	if (SwipePoints[PointIndex].Weight < 0)
		return;

	PointAim = Rotator(Vector(SwipePoints[PointIndex].Offset) >> Aim);

	MeleeDoTrace(
		StartTrace,
		PointAim,
		PointIndex == WallHitPoint,
		SwipePoints[PointIndex].Weight
	);

	while (SwipeHits.Length > 0)
	{
		HitPawn = KFPawn(SwipeHits[0].Victim);

		ApplyMeleeDamage(
			SwipeHits[0].Victim,
			SwipeHits[0].HitLoc,
			StartTrace,
			SwipeHits[0].HitDir
		);

		if (HitPawn != none && MeleeHitSounds.Length > 0)
		{
			Weapon.PlaySound(MeleeHitSounds[Rand(MeleeHitSounds.Length)],SLOT_None,MeleeHitVolume,,,,false);
		}

		SwipeHits.Remove(0, 1);
	}
}

function Notify_SwipePoint1()
{
	ProcessSwipePoint(0);
}

function Notify_SwipePoint2()
{
	// Process Swipe Point 1
}

function Notify_SwipePoint3()
{
	// Process Swipe Point 2
}

function Notify_SwipePoint4()
{
	// Process Swipe Point 3
}

function Notify_SwipePoint5()
{
	// Process Swipe Point 4
}


//=============================================================================
// MELEE TRACE
//=============================================================================

function MeleeDoTrace(Vector InitialStart, Rotator Dir, bool bWallHitter, int Weight)
{
	local int i;
	local Vector End;
	local Vector X;
	local Vector HitLocation;
	local Vector HitNormal;
	local Vector Start;
	local Vector WaterHitLocation;
	local Vector LastHitLocation;
	local float Dist;
	local Actor Other;
	local Actor LastOther;
	local Material HitMaterial;

	Dist = MaxRange();
	
	Start = InitialStart;
	X = Normal(Vector(Dir));
	End = Start + X * Dist;

	LastHitLocation = End;

	Weapon.bTraceWater = true;

	while (Dist > 0)
	{
		Other = Trace(
			HitLocation,
			HitNormal,
			End,
			Start,
			true,
			TraceExtent,
			HitMaterial
		);

		if (Other == none)
			break;

		Dist -= VSize(HitLocation - Start);

		if (Dist < 0)
			Dist = 0;

		LastHitLocation = HitLocation;

		//-------------------------------------------------------------------------
		// Ignore client-only actors when appropriate.
		//-------------------------------------------------------------------------

		if (Level.NetMode == NM_Client)
		{
			if (Other.Role != ROLE_Authority && !Other.bWorldGeometry)
				break;
		}

		//-------------------------------------------------------------------------
		// Water handling.
		//-------------------------------------------------------------------------

		if (bWallHitter &&
			(FluidSurfaceInfo(Other) != none ||
			(PhysicsVolume(Other) != none && PhysicsVolume(Other).bWaterVolume)))
		{
			if (VSize(HitLocation - Start) > 1.0)
				WaterHitLocation = HitLocation;

			Start = HitLocation;
			End = Start + X * Dist;

			Weapon.bTraceWater = false;
			continue;
		}

		//-------------------------------------------------------------------------
		// Actor hit.
		//-------------------------------------------------------------------------

		if (!Other.bWorldGeometry && Other != LastOther)
		{
			for (i = 0; i < SwipeHits.Length; i++)
			{
				if (SwipeHits[i].Victim == Other)
				{
					if (SwipeHits[i].Weight < Weight)
					{
						SwipeHits.Remove(i, 1);
						i--;
					}
					else
					{
						break;
					}
				}
			}

			if (i >= SwipeHits.Length)
			{
				SwipeHits.Length = SwipeHits.Length + 1;

				SwipeHits[SwipeHits.Length - 1].Victim = Other;
				SwipeHits[SwipeHits.Length - 1].Weight = Weight;
				SwipeHits[SwipeHits.Length - 1].HitLoc = HitLocation;
				SwipeHits[SwipeHits.Length - 1].HitDir = X;

				LastOther = Other;
			}

			if (Mover(Other) == none)
				break;
		}

		//-------------------------------------------------------------------------
		// World geometry / movers.
		//-------------------------------------------------------------------------

		if (Other.bWorldGeometry || Mover(Other) != none)
		{
			if (MeleeHitEffectClass != none)
				Spawn(MeleeHitEffectClass,,, HitLocation, rotator(HitLocation - InitialStart));

			break;
		}

		//-------------------------------------------------------------------------
		// Still inside the same actor.
		//-------------------------------------------------------------------------

		if (Other == Instigator || Other == LastOther)
		{
			Start = HitLocation + X * Other.CollisionRadius * 2;
			End = Start + X * Dist;
			continue;
		}

		break;
	}

	Weapon.bTraceWater = false;
}

//=============================================================================
// MELEE ANIMATION
//=============================================================================

function UpdateMeleeAnimation()
{
    if (ThisModeNum != 2)
        return;

    PreFireAnim = MeleePrepAnim;
    FireAnim = MeleeFireAnim;
}

//=============================================================================
// MELEE HOLD ANIMATION
//=============================================================================

simulated function PlayMeleeHold()
{
    if (Weapon == none)
        return;

    UpdateMeleeAnimation();

    bMeleeHolding = true;
    bMeleeStrikeAnimationPlayed = false;

    if (Weapon.Mesh != none && PreFireAnim != '' && Weapon.HasAnim(PreFireAnim))
    {
        Weapon.PlayAnim(PreFireAnim, 1.0, 0.0);
    }
}


//=============================================================================
// DAMAGE APPLICATION
//=============================================================================

function ApplyMeleeDamage(Actor Victim,Vector HitLocation,Vector TraceStart,Vector HitDir)
{
    local KFPawn HitPawn;
    local KFWeaponAttachment WeapAttach;
    local float Damage;
    local float DamageFactor;
    local array<int> HitPoints;

    if (Victim == none || Victim == Instigator)
    {
        return;
    }

    Weapon.PlaySound(Sound'KF_AxeSnd.Axe_HitFlesh',SLOT_None,1.0,,,,false);

    DamageFactor = GetDamageFactor(
        Victim,
        TraceStart,
        HitLocation
    );

    Damage = MeleeDamageMax * DamageFactor;

    HitPawn = KFPawn(Victim);

    if (HitPawn != none)
    {
        if (HitPawn.bDeleteMe)
            return;

        HitPawn.ProcessLocationalDamage(
            Damage,
            Instigator,
            HitLocation,
            Momentum * HitDir,
            DamageType,
            HitPoints
        );
    }
    else
    {
        Victim.TakeDamage(
            Damage,
            Instigator,
            HitLocation,
            Momentum * HitDir,
            DamageType
        );
    }

    WeapAttach = KFWeaponAttachment(Weapon.ThirdPersonActor);
    if (WeapAttach != none)
    {
        WeapAttach.UpdateHit(
            Victim,
            HitLocation,
            Normal(HitLocation - TraceStart)
        );
    }
}


//=============================================================================
// MELEE LUNGE
//=============================================================================

function DoMeleeLunge()
{
    local Vector LungeDirection;
    local float ChargeTime;
    local float LungeAmount;

    if (!bCanLunge)
        return;

    if (Instigator == None)
        return;

    if (Instigator.Physics != PHYS_Walking)
        return;

    if (MaxBonusHoldTime <= 0.0 || HoldStartTime == 0.0)
        return;

    ChargeTime = Level.TimeSeconds - HoldStartTime;

    LungeAmount = FClamp(ChargeTime / MaxBonusHoldTime, 0.0, 1.0) * LungeSpeed;

    if (LungeAmount <= 0.0)
        return;

    LungeDirection = Vector(Instigator.Rotation);
    LungeDirection.Z = 0.0;
    LungeDirection = Normal(LungeDirection);

    Instigator.AddVelocity(LungeDirection * LungeAmount);
}


//=============================================================================
// RELEASE / STRIKE
//=============================================================================

simulated event ModeDoFire()
{
	if (!AllowFire())
		return;

	if (MaxHoldTime > 0.0)
		HoldTime = FMin(HoldTime, MaxHoldTime);

	if (Weapon.Role == ROLE_Authority)
	{
		DoFireEffect();

		if (Instigator == none || Instigator.Controller == none)
			return;

		Instigator.DeactivateSpawnProtection();

		DoMeleeLunge();
	}

	Super(BallisticInstantFire).ModeDoFire();

	if (Instigator.IsLocallyControlled() && ThisModeNum == 2)
		ShakeView();

	if (Instigator.IsLocallyControlled())
	{
		if (!bMeleeStrikeAnimationPlayed)
			PlayFiring();
	}
	else
	{
		ServerPlayFiring();
	}

	Load = AmmoPerFire;
	HoldTime = 0.0;

	if (BallisticWeapon(Weapon) != none)
		BallisticWeapon(Weapon).SetDefaultGunLength();

	if (Instigator.PendingWeapon != Weapon && Instigator.PendingWeapon != none)
	{
		bIsFiring = false;
		Weapon.PutDown();
	}
}


//=============================================================================
// CHARGE / HOLD
//=============================================================================

simulated event ModeHoldFire()
{
	if (!AllowFire())
		return;

	if (!bHasPrep)
	{
		ModeDoFire();
		return;
	}

	if (HoldStartTime == 0.0)
	{
		HoldStartTime = Level.TimeSeconds;
		PlayMeleeHold();
	}

	if (BallisticWeapon(Weapon) != none)
	{
		BallisticWeapon(Weapon).SetMeleeGunLength();
	}
}


//=============================================================================
// STRIKE ANIMATION
//=============================================================================

function PlayFiring()
{
	UpdateMeleeAnimation();

	bMeleeHolding = false;
	bMeleeStrikeAnimationPlayed = true;

	if (Weapon.Mesh != none && FireAnim != '' && Weapon.HasAnim(FireAnim))
		Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);

	if (FireSound != none)
		Weapon.PlaySound(FireSound, SLOT_Interact, TransientSoundVolume);
		
	ClientPlayForceFeedback(FireForce);

	FireCount++;
}

//=============================================================================
// SERVER STRIKE ANIMATION
//=============================================================================

function ServerPlayFiring()
{
    UpdateMeleeAnimation();

    if (Weapon.Mesh != none && FireAnim != '' && Weapon.HasAnim(FireAnim))
    {
        Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
    }
}

//=============================================================================
// BERSERKER
//=============================================================================

function StartBerserk()
{
	MeleeDamageMin = default.MeleeDamageMin * 1.33;
	MeleeDamageMax = default.MeleeDamageMax * 1.33;

	FireRate = default.FireRate * 0.75;
	FireAnimRate = default.FireAnimRate / 0.75;
}

function StopBerserk()
{
	MeleeDamageMin = default.MeleeDamageMin;
	MeleeDamageMax = default.MeleeDamageMax;

	FireRate = default.FireRate;
	FireAnimRate = default.FireAnimRate;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	RecoilRate=0.000000
	maxVerticalRecoilAngle=0
	maxHorizontalRecoilAngle=0
	ShakeOffsetMag=(X=0.0,Y=0.0,Z=0.0)
	ShakeOffsetRate=(X=0.0,Y=0.0,Z=0.0)
	ShakeOffsetTime=0.0
	ShakeRotMag=(X=0.0,Y=0.0,Z=0.0)
	ShakeRotRate=(X=0.0,Y=0.0,Z=0.0)
	ShakeRotTime=0.0
	bFiringDoesntAffectMovement=True
	MeleeHitSounds(0)=Sound'KF_AxeSnd.Axe_HitFlesh'
    MeleeHitVolume=1.000000
	
	bCanLunge=False
	LungeSpeed=250.000000

    SwipePoints(0)=(Weight=3,Offset=(Yaw=1280),Delay=0.00)
	SwipePoints(1)=(Weight=5,Offset=(Yaw=-1280),Delay=0.00)
	SwipePoints(2)=(Weight=6,Delay=0.00)
	SwipePoints(3)=(Weight=4,Offset=(Yaw=-1280),Delay=0.00)
	SwipePoints(4)=(Weight=2,Offset=(Yaw=-2560),Delay=0.00)

	FireSound=Sound'BWKF_WD001_M806_SN.M806.M806MeleeFire'
    StereoFireSoundRef="BWKF_WD001_M806_SN.M806.M806MeleeFire"

	WallHitPoint=2
	NumSwipePoints=5

	TraceExtent=(X=0.000000,Y=15.000000,Z=15.000000)

	MaxBonusHoldTime=1.500000

	bCanBackstab=True

	TraceRange=145.000000

	MeleeDamageMin=50.000000
	MeleeDamageMax=100.000000

	ChargeDamageBonusFactor=1.000000

	FlankDamageMult=1.150000
	BackDamageMult=1.300000

	TweenTime=0.100000
	FireRate=0.800000

	DamageType=Class'KFMod.DamTypeMelee'
	MeleeHitEffectClass=class'BW_Core_KF.BallisticMeleeWeaponHitEffectsDull'
	
	bHasPrep=True
	bFireOnRelease=True
	bWaitForRelease=True
	bModeExclusive=True

	MeleePrepAnim="MeleePrep"
	MeleeFireAnim="MeleeFire"

	AmmoPerFire=0
}