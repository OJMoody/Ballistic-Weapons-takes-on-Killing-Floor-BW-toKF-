//=============================================================================
// BallisticInstantFire
//=============================================================================
class BallisticInstantFire extends KFFire;

var bool bDualFireLeft;
var bool bLastDualFireLeft;

var Emitter FlashEmitterLeft;

var int BurstCount;
var int MaxBurst;
var bool bBurstMode;
var bool bBurstComplete;
var float BurstFireRateFactor;

var() class<Actor> HitEffectClass;

var() bool bAltFire;

var int ClientStartAmmo;

var bool bSkipFireAnimation;

//=============================================================================
// BRASS EJECTION
//=============================================================================

var() class<Actor> BrassClass;
var() name BrassBone;
var() name BrassBoneLeft;
var() bool bBrassOnCock;
var() vector BrassOffset;

//=============================================================================
// BERSERK
//=============================================================================

function StartBerserk()
{
	DamageMin = default.DamageMin * 1.33;
	DamageMax = default.DamageMax * 1.33;
}

function StopBerserk()
{
	DamageMin = default.DamageMin;
	DamageMax = default.DamageMax;
}

function StartSuperBerserk()
{
}


//=============================================================================
// BRASS EJECTION
//=============================================================================

function EjectBrass()
{
    local vector Start, X, Y, Z;
    local vector ViewOffset;
    local Coords C;
    local Actor BrassActor;
    local BallisticWeapon BW;
    local name EjectorBone;
    local int i;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    BW = BallisticWeapon(Weapon);

    if (BW == None || Instigator == None || BrassClass == None)
        return;

    if (Level.DetailMode < DM_High)
        return;

    if (!Instigator.IsFirstPerson())
        return;

    if (PlayerController(Instigator.Controller) == None)
        return;

    if (PlayerController(Instigator.Controller).ViewTarget != Instigator)
        return;

    // Select the appropriate ejector bone.
    EjectorBone = BrassBone;

    if (BW.bDualWeapon && bLastDualFireLeft)
		EjectorBone = BrassBoneLeft;

    C = Weapon.GetBoneCoords(EjectorBone);

    ViewOffset = (0.9 / Weapon.DisplayFOV * 100
        * vect(1,0,0) * Instigator.ModifiedPlayerViewOffset(Weapon).X)
        >> Instigator.GetViewRotation();

    Weapon.GetViewAxes(X, Y, Z);

    Start = C.Origin
        + X * BrassOffset.X
        + Y * BrassOffset.Y
        + Z * BrassOffset.Z;

    BrassActor = Weapon.Spawn(BrassClass,,, Start, Rotator(C.XAxis));

    if (BrassActor == None)
        return;

    BrassActor.bHidden = true;

    i = BW.FPBrassList.Length;
    BW.FPBrassList.Length = i + 1;

    BW.FPBrassList[i].BrassActor = BrassActor;
    BW.FPBrassList[i].KillTime = Level.TimeSeconds + 0.35;
    BW.FPBrassList[i].WorldOffsetCorrection = ViewOffset;
}


//=============================================================================
// FIRE MODE
//=============================================================================

simulated function SwitchWeaponMode(byte NewMode)
{
	local BallisticWeapon BW;

	BurstCount = 0;
	bBurstComplete = false;

	BW = BallisticWeapon(Weapon);

	if (BW == None || NewMode >= BW.WeaponModes.Length)
		return;

	if (BW.WeaponModes[NewMode].ModeID ~= "WM_Burst" || BW.WeaponModes[NewMode].ModeID ~= "WM_BigBurst")
	{
		bBurstMode = true;
		MaxBurst = int(BW.WeaponModes[NewMode].Value);
		bWaitForRelease = false;
		bNowWaiting = false;
	}
	else if (BW.WeaponModes[NewMode].ModeID ~= "WM_FullAuto")
	{
		bBurstMode = false;
		MaxBurst = 0;
		bBurstComplete = false;
		bWaitForRelease = false;
		bNowWaiting = false;
	}
	else
	{
		bBurstMode = false;
		MaxBurst = 0;
		bBurstComplete = false;
		bWaitForRelease = true;
		bNowWaiting = false;
	}
}

simulated function ResetBurst()
{
	BurstCount = 0;
	bBurstComplete = false;
	bWaitForRelease = true;
	bNowWaiting = false;
}


//=============================================================================
// ALLOW FIRE
//=============================================================================

simulated function bool AllowFire()
{
	local BallisticWeapon BW;

	BW = BallisticWeapon(Weapon);

	if (BW != None && (BW.IsHoldingMelee() || BW.IsActionLocked()))
		return false;

	if (bBurstMode && bBurstComplete)
		return false;

	if (KFWeapon(Weapon).bIsReloading)
		return false;

	if (KFPawn(Instigator).SecondaryItem != None)
		return false;

	if (KFPawn(Instigator).bThrowingNade)
		return false;

	if (KFWeapon(Weapon).MagAmmoRemaining < 1)
	{
		if (Weapon.Role < ROLE_Authority && bIsFiring && FireCount < ClientStartAmmo)
			return Super(WeaponFire).AllowFire();

		return false;
	}

	return Super(WeaponFire).AllowFire();
}

function PlayWeaponFireAnimation(name AnimName, float AnimRate, float TweenTime)
{
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (BW != None)
        BW.PlayFireAnimation(AnimName, AnimRate, TweenTime, 0);
    else
        Weapon.PlayAnim(AnimName, AnimRate, TweenTime);
}

function PlayFiring()
{
	local float RandPitch;
	local BallisticWeapon BW;

	BW = BallisticWeapon(Weapon);

	if (BW != None && BW.bDualWeapon)
		bLastDualFireLeft = bDualFireLeft;

	if (!bSkipFireAnimation && Weapon.Mesh != None && (BW == None || (!BW.bIsReloading && !BW.bBallisticReload)))
	{
		if (FireCount > 0)
		{
			if (KFWeap.bAimingRifle)
			{
				if (BW != None && BW.bDualWeapon)
					BW.PlayDualFireAnimation(bLastDualFireLeft);
				else if (Weapon.HasAnim(FireLoopAimedAnim))
					Weapon.PlayAnim(FireLoopAimedAnim, FireLoopAnimRate, 0.0);
				else if (Weapon.HasAnim(FireAimedAnim))
					PlayWeaponFireAnimation(FireAimedAnim, FireAnimRate, TweenTime);
				else
					PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
			}
			else
			{
				if (BW != None && BW.bDualWeapon)
					BW.PlayDualFireAnimation(bLastDualFireLeft);
				else if (Weapon.HasAnim(FireLoopAnim))
					PlayWeaponFireAnimation(FireLoopAnim, FireLoopAnimRate, 0.0);
				else
					PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
			}
		}
		else
		{
			if (KFWeap.bAimingRifle)
			{
				if (BW != None && BW.bDualWeapon)
					BW.PlayDualFireAnimation(bLastDualFireLeft);
				else if (Weapon.HasAnim(FireAimedAnim))
					Weapon.PlayAnim(FireAimedAnim, FireAnimRate, TweenTime);
				else
					Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
			}
			else
			{
				if (BW != None && BW.bDualWeapon)
					BW.PlayDualFireAnimation(bLastDualFireLeft);
				else
					Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
			}
		}
	}

	if (Weapon.Instigator != None && Weapon.Instigator.IsLocallyControlled() && Weapon.Instigator.IsFirstPerson() && StereoFireSound != None)
	{
		if (bRandomPitchFireSound)
		{
			RandPitch = FRand() * RandomPitchAdjustAmt;

			if (FRand() < 0.5)
				RandPitch *= -1.0;
		}

		Weapon.PlayOwnedSound(StereoFireSound, SLOT_None, TransientSoundVolume * 0.85,, TransientSoundRadius, (1.0 + RandPitch), false);
	}
	else
	{
		if (bRandomPitchFireSound)
		{
			RandPitch = FRand() * RandomPitchAdjustAmt;

			if (FRand() < 0.5)
				RandPitch *= -1.0;
		}

		Weapon.PlayOwnedSound(FireSound, SLOT_None, TransientSoundVolume,, TransientSoundRadius, (1.0 + RandPitch), false);
	}

	ClientPlayForceFeedback(FireForce);

	ShakeView();

	FireCount++;

	if (BW != None && BW.bDualWeapon)
		bDualFireLeft = !bDualFireLeft;
}


//=============================================================================
// TRACE
//=============================================================================

simulated function SpawnFirstPersonTracer(vector HitLocation)
{
    local BallisticAttachment BA;
    local BallisticWeapon BW;
    local BCTraceEmitter Tracer;
    local vector SpawnLoc;
    local float Dist;
    local name MuzzleBone;

    if (Level.NetMode == NM_DedicatedServer)
        return;

    if (Instigator == None || !Instigator.IsLocallyControlled() || !Instigator.IsFirstPerson())
        return;

    BW = BallisticWeapon(Weapon);
    BA = BallisticAttachment(Weapon.ThirdPersonActor);

    if (BW == None || BA == None || !BA.bDoFiringEffects || BA.mTracerClass == None)
        return;

    MuzzleBone = BA.RightTracerBone;

	if (BW.bDualWeapon && bLastDualFireLeft)
		MuzzleBone = BA.LeftTracerBone;

    if (MuzzleBone == '')
        return;

    SpawnLoc = Weapon.GetBoneCoords(MuzzleBone).Origin;
    Dist = VSize(HitLocation - SpawnLoc);

    if (Dist <= BA.mTracerMinDistance)
        return;

    Tracer = BCTraceEmitter(Weapon.Spawn(BA.mTracerClass, Weapon,, SpawnLoc, Rotator(HitLocation - SpawnLoc)));

    if (Tracer != None)
        Tracer.Initialize(Dist);
}

function DoTrace(Vector Start, Rotator Dir)
{
    local Vector X, Y, Z, End, HitLocation, HitNormal, ArcEnd;
    local Actor Other;
    local KFWeaponAttachment WeapAttach;
    local array<int> HitPoints;
    local KFPawn HitPawn;

    MaxRange();

    Weapon.GetViewAxes(X, Y, Z);

    if (Weapon.WeaponCentered())
        ArcEnd = (Instigator.Location + Weapon.EffectOffset.X * X + 1.5 * Weapon.EffectOffset.Z * Z);
    else
        ArcEnd = (Instigator.Location + Instigator.CalcDrawOffset(Weapon) + Weapon.EffectOffset.X * X + Weapon.Hand * Weapon.EffectOffset.Y * Y + Weapon.EffectOffset.Z * Z);

    X = Vector(Dir);
    End = Start + TraceRange * X;
    Other = Instigator.HitPointTrace(HitLocation, HitNormal, End, HitPoints, Start,, 1);

    WeapAttach = KFWeaponAttachment(Weapon.ThirdPersonActor);

    if (Other != None && Other != Instigator && Other.Base != Instigator)
    {
        if (!Other.bWorldGeometry)
        {
            HitPawn = KFPawn(Other);

            if (HitPawn != None)
            {
                if (!HitPawn.bDeleteMe)
                    HitPawn.ProcessLocationalDamage(DamageMax, Instigator, HitLocation, Momentum * X, DamageType, HitPoints);
            }
            else if (!Other.IsA('HitScanBlockingVolume') && !Other.IsA('ExtendedZCollision'))
            {
                Other.TakeDamage(DamageMax, Instigator, HitLocation, Momentum * X, DamageType);
            }
        }
        else
        {
            HitLocation = HitLocation + 2.0 * HitNormal;
        }
    }
    else
    {
        Other = None;
        HitLocation = End;
        HitNormal = Normal(Start - End);
    }

    // Update the attachment once for every shot, including misses.
    if (WeapAttach != None)
    {
        if (BallisticAttachment(WeapAttach) != None)
            BallisticAttachment(WeapAttach).BallisticHitEffectClass = HitEffectClass;

        WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
    }
}

simulated event ModeDoFire()
{
	local float Rec;
	local float BurstRate;
	local Vector ForwardDir;
	local float ForwardSpeed;
	local float MovementScale;

	if (!AllowFire())
		return;

	if (bBurstMode && BurstCount == 0)
	{
		bWaitForRelease = false;
		bNowWaiting = false;
		bBurstComplete = false;
	}

	if (Instigator == None || Instigator.Controller == None)
		return;

	Spread = GetSpread();

	Rec = GetFireSpeed();

	FireRate = default.FireRate / Rec;
	FireAnimRate = default.FireAnimRate * Rec;
	ReloadAnimRate = default.ReloadAnimRate * Rec;

	Rec = 1;

	if (KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo) != None && KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill != None)
	{
		Spread *= KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill.Static.ModifyRecoilSpread(KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo), self, Rec);
	}

	LastFireTime = Level.TimeSeconds;

	if (BallisticMeleeFire(self) == None)
	{
		if (Weapon.Owner != None)
		{
			if (AllowFire() && !bFiringDoesntAffectMovement && Weapon.Owner.Physics != PHYS_Falling)
			{
				ForwardDir = Vector(Instigator.Rotation);
				ForwardDir.Z = 0;
				ForwardDir = Normal(ForwardDir);

				ForwardSpeed = Weapon.Owner.Velocity Dot ForwardDir;

				if (ForwardSpeed > 0)
				{
					if (FireRate > 0.25)
						MovementScale = 0.1;
					else
						MovementScale = 0.5;

					Weapon.Owner.Velocity -= ForwardDir * ForwardSpeed * (1.0 - MovementScale);
				}
			}
		}
	}

	if (BallisticMeleeFire(self) != None)
	{
		bFiringDoesntAffectMovement = true;
		Super.ModeDoFire();
		bFiringDoesntAffectMovement = default.bFiringDoesntAffectMovement;
	}
	else
		Super.ModeDoFire();

	if (Instigator.IsLocallyControlled())
	{
		if (bDoClientRagdollShotFX && Weapon.Level.NetMode == NM_Client)
			DoClientOnlyFireEffect();
	}

	if (bBurstMode)
	{
		BurstCount++;

		if (BurstCount >= MaxBurst)
		{
			bBurstComplete = true;

			// The third shot uses the normal FireRate before the
			// firing system gets a chance to continue.
			NextFireTime = Level.TimeSeconds + FireRate;

			bWaitForRelease = true;
			bNowWaiting = true;
		}
		else
		{
			BurstRate = FireRate * BurstFireRateFactor;
			NextFireTime = Level.TimeSeconds + BurstRate;
		}
	}

	Load = AmmoPerFire;
	HoldTime = 0;

	if (Instigator.PendingWeapon != Weapon && Instigator.PendingWeapon != None)
	{
		bIsFiring = false;
		Weapon.PutDown();
	}
}

simulated function StopFiring()
{
	Super.StopFiring();

	if (bBurstMode)
	{
		BurstCount = 0;
		bBurstComplete = false;
		bWaitForRelease = true;
		bNowWaiting = true;
		NextFireTime = Level.TimeSeconds + FireRate;
	}
	else
	{
		BurstCount = 0;
		bBurstComplete = false;
	}
}

simulated function InitEffects()
{
	local BallisticWeapon BW;
	local name FlashBoneRight;
	local name FlashBoneLeft;

	Super.InitEffects();

	BW = BallisticWeapon(Weapon);

	if (BW == None)
		return;

	FlashBoneRight = BW.FlashBoneRight;
	FlashBoneLeft = BW.FlashBoneLeft;

	if (bAltFire)
	{
		FlashBoneRight = BW.AltFlashBoneRight;
		FlashBoneLeft = BW.AltFlashBoneLeft;
	}

	if (BW.bDualWeapon)
	{
		if (FlashEmitterLeft == None && FlashEmitterClass != None)
		{
			FlashEmitterLeft = Weapon.Spawn(FlashEmitterClass);
			Weapon.AttachToBone(FlashEmitterLeft, FlashBoneLeft);
		}

		if (FlashEmitter != None)
			Weapon.AttachToBone(FlashEmitter, FlashBoneRight);
	}
	else if (FlashEmitter != None)
	{
		Weapon.AttachToBone(FlashEmitter, FlashBoneRight);
	}
}

function FlashMuzzleFlash()
{
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (BW == None || !BW.bDualWeapon)
    {
        Super.FlashMuzzleFlash();

        if (!bBrassOnCock)
            EjectBrass();

        return;
    }

    if (bLastDualFireLeft)
    {
        if (FlashEmitterLeft != None)
            FlashEmitterLeft.Trigger(Weapon, Instigator);
    }
    else
    {
        if (FlashEmitter != None)
            FlashEmitter.Trigger(Weapon, Instigator);
    }

    if (!bBrassOnCock)
        EjectBrass();
}

simulated function DestroyEffects()
{
	Super.DestroyEffects();

	if (FlashEmitterLeft != None)
	{
		FlashEmitterLeft.Destroy();
		FlashEmitterLeft = None;
	}
}

simulated function ResetDualFire()
{
	bDualFireLeft = false;
	bLastDualFireLeft = false;
}

//=============================================================================
// DEFAULTS
//=============================================================================

defaultproperties
{
	DamageType=Class'KFMod.DamTypeDualies'
	DamageMin=25
	DamageMax=35
	Momentum=10000.000000
	bPawnRapidFireAnim=True
	bAttachSmokeEmitter=True
	TransientSoundVolume=1.8
	FireSound=Sound'KF_9MMSnd.9mm_Fire'
	StereoFireSoundRef="KF_9MMSnd.9mm_FireST"
	NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
	FireForce="AssaultRifleFire"
	FireRate=0.175
	BurstFireRateFactor=0.75
	RecoilRate=0.07
	maxVerticalRecoilAngle=300
	maxHorizontalRecoilAngle=50
	FireAnimRate=1.0
	TweenTime=0.025
	AmmoClass=Class'KFMod.SingleAmmo'
	AmmoPerFire=1
	BotRefireRate=0.350000
	FlashEmitterClass=Class'ROEffects.MuzzleFlash1stMP'
	HitEffectClass=class'BW_Core_KF.BallisticWeaponHitEffects'
	aimerror=30.000000
	Spread=0.015000
	SpreadStyle=SS_Random
	bWaitForRelease=true
	ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
	ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
	ShakeOffsetTime=2.0
	ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
	ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
	ShakeRotTime=3.0
	bRandomPitchFireSound=false
	FireAimedAnim=SightFire
	
	BrassBone="ejector"
	BrassBoneLeft="ejector-2"
	bBrassOnCock=False
	BrassOffset=(X=0,Y=0,Z=0)
	
	ShellEjectClass=None
	ShellEjectBoneName=ejector
}