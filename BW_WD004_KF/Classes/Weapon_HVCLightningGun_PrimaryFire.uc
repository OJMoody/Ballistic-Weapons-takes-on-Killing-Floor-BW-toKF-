class Weapon_HVCLightningGun_PrimaryFire extends BallisticInstantFire;

//=============================================================================
// LIGHTNING TARGET TRACKING
//=============================================================================

var Weapon_HVCLightningGun_Main LG;
var Actor HVCFlashEmitter;
var bool bHVCPrimarySoundStarted;

var() BUtil.FullSound PrimaryFireStartSound;
var() sound PrimaryFireLoopSound;

struct ZappedTarget
{
    var() Pawn Vic;
    var() float Zaps;
};

var array<ZappedTarget> OldTargets;

struct ZapLure
{
    var() vector Loc;
    var() float Zaps;
    var float LastSeenTime;
};

var array<ZapLure> OldLures;

var bool bFPFlashEmitterScaled;


//=============================================================================
// TARGET ACQUISITION AND DAMAGE
//=============================================================================

simulated function InitEffects()
{
}

function float MaxRange()
{
    return 1200;
}

simulated function FlashMuzzleFlash()
{
}

function PlayFiring()
{
    local name CurrentAnim;
    local float CurrentFrame, CurrentRate;

    Weapon.GetAnimParams(0, CurrentAnim, CurrentFrame, CurrentRate);

    if (CurrentAnim != FireLoopAnim)
        Weapon.LoopAnim(FireLoopAnim, FireAnimRate, 0.0);

    ClientPlayForceFeedback(FireForce);
    FireCount++;

    LG = Weapon_HVCLightningGun_Main(Weapon);

    // A new firing sequence has started.
    if (LG != None)
        LG.bHVCFireEndPending = False;

    // Start the firing sound sequence only once per trigger hold.
    if (!bHVCPrimarySoundStarted)
    {
        bHVCPrimarySoundStarted = True;

        class'BUtil'.static.PlayFullSound(
            Weapon,
            PrimaryFireStartSound,
            true
        );
    }

    // Create the muzzle flash emitter.
    if (HVCFlashEmitter == None)
    {
        class'BUtil'.static.InitMuzzleFlash(
            HVCFlashEmitter,
            class'BW_WD004_KF.Weapon_HVCLightningGun_FlashEmitter',
            Weapon.DrawScale,
            Weapon,
            'tip'
        );

        if (HVCFlashEmitter != None)
            class'BallisticEmitter'.static.ScaleEmitter(
                Emitter(HVCFlashEmitter),
                0.9
            );
    }

    // Use the muzzle flash emitter as an independent looping sound owner.
    if (HVCFlashEmitter != None)
    {
        HVCFlashEmitter.AmbientSound = PrimaryFireLoopSound;
        HVCFlashEmitter.SoundVolume = 255;
    }
}

//=============================================================================
// WALL LURE CLEANUP
//=============================================================================

function UpdateOldLures()
{
    local int i;

    for (i = 0; i < OldLures.Length; i++)
    {
        if (OldLures[i].Loc == vect(0,0,0))
            continue;

        if (Level.TimeSeconds - OldLures[i].LastSeenTime > 0.5)
        {
            OldLures[i].Loc = vect(0,0,0);
            OldLures[i].Zaps = 0;
        }
    }
}

function DoFireEffect()
{
    local Actor Victims, T;
    local vector Dir, ZapMomentum, HitLoc, HitNorm, AimDir, Start;
    local Rotator Aim;
    local array<Actor> Targets;
    local float Dist, TotalWallZaps, Dmg, TotalPlayerZaps, ZapFactor;
    local class<DamageType> DT;
    local int i;
    local array<int> Lures;
    local array<int> TargIndexes;
    local array<vector> Vecs;
	local float AimThreshold;

    if (Instigator == None || Weapon == None || Instigator.Health < 1)
        return;
		
	LG = Weapon_HVCLightningGun_Main(Weapon);
	
	// Underwater primary fire triggers one discharge instead of lightning.
	if (Instigator.PhysicsVolume != None &&
		Instigator.PhysicsVolume.bWaterVolume)
	{
		if (!LG.bPrimaryWaterDischarged)
		{
			LG.bPrimaryWaterDischarged = True;
			LG.DoWaterDischarge();
			LG.StopLightningEffects();
		}

		return;
	}

	// Allow another discharge after leaving the water.
	LG.bPrimaryWaterDischarged = False;

    // Do not maintain lightning effects without ammunition or at maximum heat.
	if ((LG != None && !LG.HasLightningAmmo()) ||
		(LG != None && LG.HeatLevel >= LG.MaxHeatLevel))
	{
		if (LG != None)
			LG.StopLightningEffects();

		StopHVCFlash();
		return;
	}
	
	if (LG != None && LG.bAimingRifle)
		AimThreshold = 0.954;
	else
		AimThreshold = 0.819;

    Start = Instigator.Location + Instigator.EyePosition();
    Aim = Instigator.GetViewRotation();
    AimDir = Vector(Aim);

	UpdateOldLures();

    // Find old wall hits.
	for (i = 0; i < OldLures.Length; i++)
	{
		if (OldLures[i].Loc == vect(0,0,0))
			continue;

		if (Weapon.FastTrace(OldLures[i].Loc, Instigator.Location) &&
			(Normal(OldLures[i].Loc - Instigator.Location) Dot AimDir) > AimThreshold)
		{
			Dist = VSize(OldLures[i].Loc - Instigator.Location);

			if (Dist < 900)
			{
				OldLures[i].LastSeenTime = Level.TimeSeconds;

				Lures[Lures.Length] = i;
				TotalWallZaps += OldLures[i].Zaps * 2 * (1 - Dist / 900);
			}
		}
	}

    // Too many wall hits to try getting new targets.
    // Just work on the old ones.
    if (Lures.Length > 1)
    {
        for (i = 0; i < OldTargets.Length; i++)
        {
            if (OldTargets[i].Vic != None &&
                OldTargets[i].Vic.Health > 0 &&
                OldTargets[i].Zaps > TotalWallZaps / 4 &&
                !OldTargets[i].Vic.HeadVolume.bWaterVolume &&
                (Normal(OldTargets[i].Vic.Location - Instigator.Location) Dot AimDir) > AimThreshold)
            {
                Dist = VSize(OldTargets[i].Vic.Location - Instigator.Location);

                if (Dist > 950)
                    continue;

                Targets[Targets.Length] = OldTargets[i].Vic;
                TargIndexes[TargIndexes.Length] = i;

                TotalPlayerZaps += OldTargets[i].Zaps +
                                   OldTargets[i].Zaps * (1 - Dist / 950);
            }
        }
    }
    else
    {
        // Find all possible victims.
        foreach Instigator.VisibleCollidingActors(class'Actor', Victims, 950, Instigator.Location)
        {
            if (Victims != Instigator &&
                Victims.Role == ROLE_Authority &&
                !Victims.IsA('FluidSurfaceInfo') &&
                !Victims.bWorldGeometry &&
                Victims.bProjTarget &&
                !Victims.bStatic &&
                Projectile(Victims) == None &&
                (Pawn(Victims) == None || Pawn(Victims).Health > 0) &&
                (!Victims.PhysicsVolume.bWaterVolume ||
                 (Pawn(Victims) != None && !Pawn(Victims).HeadVolume.bWaterVolume)))
            {
                Dir = Normal(Victims.Location - Instigator.Location);

                if ((Dir Dot AimDir) > AimThreshold)
                {
                    Targets[Targets.Length] = Victims;

                    if (Pawn(Victims) != None)
                    {
                        for (i = 0; i < OldTargets.Length; i++)
                        {
                            if (OldTargets[i].Vic == Victims)
                            {
                                Dist = VSize(Victims.Location - Instigator.Location);

                                TotalPlayerZaps += OldTargets[i].Zaps +
                                                   OldTargets[i].Zaps * (1 - Dist / 950);

                                TargIndexes[TargIndexes.Length] = i;
                                break;
                            }
                        }

                        if (i >= OldTargets.Length)
                        {
                            OldTargets.Length = OldTargets.Length + 1;
                            OldTargets[OldTargets.Length - 1].Vic = Pawn(Victims);
                            TargIndexes[TargIndexes.Length] = OldTargets.Length - 1;
                        }
                    }
                    else
                    {
                        TotalPlayerZaps += 0.8;
                        TargIndexes[TargIndexes.Length] = -1;
                    }
                }
            }
        }
    }

    // No victims, try attacking more walls.
    if (TotalPlayerZaps < 5.0 && Lures.Length < 3 && FRand() > 0.65)
    {
        T = Trace(
			HitLoc,
			HitNorm,
			Start + (Vector(Aim) + VRand() * Spread) * 800,
			Start,
			true
		);

        if (T != None && T.bWorldGeometry)
        {
            OldLures.Length = OldLures.Length + 1;
			OldLures[OldLures.Length - 1].Loc = HitLoc;
			OldLures[OldLures.Length - 1].Zaps = 1.0;
			OldLures[OldLures.Length - 1].LastSeenTime = Level.TimeSeconds;
			Lures[Lures.Length] = OldLures.Length - 1;
        }
    }

    // Zap the walls.
    TotalWallZaps = 0;

    for (i = 0; i < Lures.Length; i++)
    {
        OldLures[Lures[i]].Zaps += 0.3;
        Vecs[Vecs.Length] = OldLures[Lures[i]].Loc;
        TotalWallZaps += OldLures[Lures[i]].Zaps;
    }

    // Zap up our victims.
    for (i = 0; i < Targets.Length; i++)
    {
        if (Targets[i] == None)
        {
            Targets.Remove(i, 1);
            TargIndexes.Remove(i, 1);
            i--;
            continue;
        }

        Dmg = DamageMin + Rand(DamageMax - DamageMin + 1);

        if (TargIndexes[i] > -1)
        {
            Dist = VSize(Targets[i].Location - Instigator.Location);

            if (TotalWallZaps > 0)
                ZapFactor = FMin(1.0,
                    (OldTargets[TargIndexes[i]].Zaps +
                     OldTargets[TargIndexes[i]].Zaps * (1 - Dist / 900)) /
                    TotalWallZaps);
            else
                ZapFactor = 1;

            if (Lures.Length < 3)
                OldTargets[TargIndexes[i]].Zaps += 0.5 * ZapFactor;

            Dmg *= ZapFactor;
        }

        Dir = Normal(Targets[i].Location - Instigator.Location);

        if ((Dir Dot AimDir) > AimThreshold)
        {
            // Apply a small pushback to Zeds hit by the lightning.
			if (Monster(Targets[i]) != None)
				ZapMomentum = Dir * 12000;
			else
				ZapMomentum = vect(0,0,0);

			DT = DamageType;

			class'BallisticDamageType'.static.GenericHurt(
				Targets[i],
				Dmg,
				Instigator,
				Targets[i].Location + Dir * -24,
				ZapMomentum,
				DT
			);
        }
    }

    if (LG != None)
	{
		if (Targets.Length > 0 || Vecs.Length > 0)
			LG.SetTargetZap(Targets, Vecs);
		else if (!LG.HasActiveZapTargets())
			LG.SetFreeZap();
	}
}

function StopFiring()
{
    Super.StopFiring();

    bHVCPrimarySoundStarted = False;

    if (LG != None)
    {
        LG.KillTargetZap();
        LG.ApplyOverheatDamage();
    }

    StopHVCFlash();
}

simulated function PlayFireEnd()
{
    Super.PlayFireEnd();

    LG = Weapon_HVCLightningGun_Main(Weapon);

    if (LG != None)
    {
        LG.bHVCFireEndPending = True;
        LG.KillTargetZap();
    }
}

simulated function DestroyEffects()
{
    if (HVCFlashEmitter != None)
    {
        HVCFlashEmitter.Destroy();
        HVCFlashEmitter = None;
    }

    Super.DestroyEffects();
}


//=============================================================================
// OVERHEAT FIRE RESTRICTION
//=============================================================================

simulated function bool AllowFire()
{
    local Weapon_HVCLightningGun_Main HVC;

    HVC = Weapon_HVCLightningGun_Main(Weapon);

    if (HVC != None && HVC.HeatLevel >= HVC.MaxHeatLevel)
        return false;

    return Super.AllowFire();
}

simulated function StopHVCFlash()
{
    if (HVCFlashEmitter != None)
    {
        // Stop LG-FireLoop before destroying its sound owner.
        HVCFlashEmitter.AmbientSound = None;

        Emitter(HVCFlashEmitter).Kill();
        HVCFlashEmitter = None;
    }
}


//=============================================================================
// RECOIL
//=============================================================================

simulated function HandleRecoil(float Rec)
{
    local rotator NewRecoilRotation;
    local KFPlayerController KFPC;
    local KFPawn KFPwn;
    local vector AdjustedVelocity;
    local float AdjustedSpeed;

    if (Instigator != None)
    {
        KFPC = KFPlayerController(Instigator.Controller);
        KFPwn = KFPawn(Instigator);
    }

    if (KFPC == None || KFPwn == None)
        return;

    if (!KFPC.bFreeCamera)
    {
        if (Weapon != None &&
            Weapon.GetFireMode(0) != None &&
            Weapon.GetFireMode(0).bIsFiring)
        {
            NewRecoilRotation.Pitch = RandRange(
                maxVerticalRecoilAngle * 0.5,
                maxVerticalRecoilAngle
            );

            NewRecoilRotation.Yaw = RandRange(
                maxHorizontalRecoilAngle * 0.5,
                maxHorizontalRecoilAngle
            );

            // Randomise vertical recoil direction.
            if (Rand(2) == 1)
                NewRecoilRotation.Pitch *= -1;

            // Randomise horizontal recoil direction.
            if (!bRecoilRightOnly && Rand(2) == 1)
                NewRecoilRotation.Yaw *= -1;

            if (RecoilVelocityScale > 0)
            {
                if (Weapon.Owner != None &&
                    Weapon.Owner.Physics == PHYS_Falling &&
                    Weapon.Owner.PhysicsVolume.Gravity.Z <
                    class'PhysicsVolume'.default.Gravity.Z)
                {
                    AdjustedVelocity = Weapon.Owner.Velocity;
                    AdjustedVelocity.Z = 0;
                    AdjustedSpeed = VSize(AdjustedVelocity);

                    NewRecoilRotation.Pitch +=
                        AdjustedSpeed * RecoilVelocityScale * 0.5;

                    NewRecoilRotation.Yaw +=
                        AdjustedSpeed * RecoilVelocityScale * 0.5;
                }
                else
                {
                    NewRecoilRotation.Pitch +=
                        VSize(Weapon.Owner.Velocity) * RecoilVelocityScale;

                    NewRecoilRotation.Yaw +=
                        VSize(Weapon.Owner.Velocity) * RecoilVelocityScale;
                }
            }

            NewRecoilRotation.Pitch +=
                (Instigator.HealthMax / Instigator.Health * 5);

            NewRecoilRotation.Yaw +=
                (Instigator.HealthMax / Instigator.Health * 5);

            NewRecoilRotation *= Rec;

            KFPC.SetRecoil(
                NewRecoilRotation,
                RecoilRate / (default.FireRate / FireRate)
            );
        }
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    DamageType=Class'BW_WD004_KF.Weapon_HVCLightningGun_DamageType'
    DamageMin=2
    DamageMax=10
    Momentum=10000.000000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    PrimaryFireStartSound=(Sound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-FireStart',Volume=1.000000,Radius=48.000000,Slot=SLOT_None,Pitch=1.000000,bAtten=True)
	PrimaryFireLoopSound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-FireLoop'
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.1
    RecoilRate=0.1
    maxVerticalRecoilAngle=300
    maxHorizontalRecoilAngle=300
    TweenTime=0.025
    AmmoClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD004_KF.Weapon_HVCLightningGun_FlashEmitter'
    aimerror=30.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    bWaitForRelease=False
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    bBrassOnCock=True
    bRandomPitchFireSound=False
}