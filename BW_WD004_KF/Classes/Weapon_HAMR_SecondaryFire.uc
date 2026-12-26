class Weapon_HAMR_SecondaryFire extends BallisticShotgunFire;

var() Vector SpawnOffset;
var Projectile Proj;

//=============================================================================
// BEACON LAUNCH
//=============================================================================

function DoFireEffect()
{
    local Vector Start, X, Y, Z;
	local Vector StartTrace, End, HitLocation, HitNormal, AimVector;
    local Rotator Aim;
    local Actor Other;

    if (Instigator == None || Weapon == None)
        return;

    Weapon.GetViewAxes(X, Y, Z);

    Start = Instigator.Location + Instigator.EyePosition();

    StartTrace.X = Start.X + X.X * SpawnOffset.X + Z.X * SpawnOffset.Z;
	StartTrace.Y = Start.Y + X.Y * SpawnOffset.X + Z.Y * SpawnOffset.Z;
	StartTrace.Z = Start.Z + X.Z * SpawnOffset.X + Z.Z * SpawnOffset.Z;

	if (!Weapon.WeaponCentered())
	{
		StartTrace.X += Weapon.Hand * Y.X * SpawnOffset.Y;
		StartTrace.Y += Weapon.Hand * Y.Y * SpawnOffset.Y;
		StartTrace.Z += Weapon.Hand * Y.Z * SpawnOffset.Y;
	}

    Aim = Instigator.Controller.Rotation;
    AimVector = Vector(Aim);
	End.X = Start.X + AimVector.X * 20000.0;
	End.Y = Start.Y + AimVector.Y * 20000.0;
	End.Z = Start.Z + AimVector.Z * 20000.0;

    Other = Trace(HitLocation, HitNormal, End, Start, true);

    if (Other != None)
        Aim = Rotator(HitLocation - StartTrace);

    Proj = Spawn(ProjectileClass, Weapon,, StartTrace, Aim);

    if (Proj != None)
        Proj.Instigator = Instigator;
}

//=============================================================================
// FIRE VALIDATION
//=============================================================================

simulated function bool AllowFire()
{
    local Weapon_HAMR_Main HAMR;

    HAMR = Weapon_HAMR_Main(Weapon);

    return Instigator != None
        && HAMR != None
        && HAMR.bAimingRifle;
}

simulated event ModeDoFire()
{
    Super.ModeDoFire();
}

function PlayFiring()
{
    // HAMR beacon launch has no firing animation.
}

function FlashMuzzleFlash()
{
    // No muzzle flash for the HAMR beacon.
    // Preserve normal brass ejection.
    if (!bBrassOnCock)
        EjectBrass();
}

simulated function HandleRecoil(float Rec)
{
    // HAMR beacon launch has no recoil.
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    maxVerticalRecoilAngle=0
    maxHorizontalRecoilAngle=0
	FireRate=0.400000
    AmmoPerFire=0
    Load=0
	bFiringDoesntAffectMovement=True
    SpawnOffset=(X=18.000000,Y=4.000000,Z=0.000000)

    ProjectileClass=Class'BW_WD004_KF.Weapon_HAMR_Beacon'
}