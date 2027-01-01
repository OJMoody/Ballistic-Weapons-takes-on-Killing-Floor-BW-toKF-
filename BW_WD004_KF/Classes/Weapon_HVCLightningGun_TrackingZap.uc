//=============================================================================
// Weapon_HVCLightningGun_TrackingZap.
//
// A special ligtning beam effect that tracks multiple targets and implements
// a hit effect at each target.
//
// by Nolan "Dark Carnivour" Richert.
// Copyright(c) 2006 RuneStorm. All Rights Reserved.
//=============================================================================
class Weapon_HVCLightningGun_TrackingZap extends BallisticEmitter;

struct LightningTarget
{
    var vector Lure;
    var actor Vic;
    var Weapon_HVCLightningGun_PlayerEffect Flash;
    var float LastSeenTime;
    var bool bActive;
    var bool bPawnTarget;
};

var array<LightningTarget> Targets;

simulated function int FindAvailableTarget()
{
    local int i;

    for (i = 0; i < Targets.Length; i++)
        if (!Targets[i].bActive)
            return i;

    Targets.Length = Targets.Length + 1;
    return Targets.Length - 1;
}

simulated function DeactivateTarget(int Index)
{
    if (Index < 0 || Index >= Targets.Length)
        return;

    if (Targets[Index].Flash != None)
    {
        Targets[Index].Flash.StopSound();
        Targets[Index].Flash.Kill();
        Targets[Index].Flash = None;
    }

    Targets[Index].Vic = None;
    Targets[Index].Lure = vect(0,0,0);
    Targets[Index].LastSeenTime = 0;
    Targets[Index].bActive = False;
    Targets[Index].bPawnTarget = False;
}

simulated function SetTargets(array<actor> Ts, array<vector> Vs)
{
    local int i, j, Slot;
    local bool bFound;

    // Retain existing Zed connections and refresh incoming targets.
    for (i = 0; i < Ts.Length; i++)
    {
        if (Ts[i] == None)
            continue;

        bFound = False;

        for (j = 0; j < Targets.Length; j++)
        {
            if (Targets[j].bActive && Targets[j].bPawnTarget
                && Targets[j].Vic == Ts[i])
            {
                Targets[j].LastSeenTime = Level.TimeSeconds;
                bFound = True;
                break;
            }
        }

        if (!bFound)
        {
            Slot = FindAvailableTarget();

            Targets[Slot].Vic = Ts[i];
            Targets[Slot].Lure = vect(0,0,0);
            Targets[Slot].LastSeenTime = Level.TimeSeconds;
            Targets[Slot].bActive = True;
            Targets[Slot].bPawnTarget = True;

            Targets[Slot].Flash = Spawn(
                class'Weapon_HVCLightningGun_PlayerEffect', Ts[i]);

            if (Targets[Slot].Flash != None)
                Targets[Slot].Flash.StartSound();
        }
    }

    // Refresh existing wall connections or create new ones.
    for (i = 0; i < Vs.Length; i++)
    {
        if (Vs[i] == vect(0,0,0))
            continue;

        bFound = False;

        for (j = 0; j < Targets.Length; j++)
        {
            if (Targets[j].bActive && !Targets[j].bPawnTarget
                && VSize(Targets[j].Lure - Vs[i]) < 100)
            {
                Targets[j].Lure = Vs[i];
                Targets[j].LastSeenTime = Level.TimeSeconds;
                bFound = True;
                break;
            }
        }

        if (!bFound)
        {
            Slot = FindAvailableTarget();

            Targets[Slot].Vic = None;
            Targets[Slot].Lure = Vs[i];
            Targets[Slot].LastSeenTime = Level.TimeSeconds;
            Targets[Slot].bActive = True;
            Targets[Slot].bPawnTarget = False;

            Targets[Slot].Flash = Spawn(
                class'Weapon_HVCLightningGun_PlayerEffect');

            if (Targets[Slot].Flash != None)
                Targets[Slot].Flash.StartSound();
        }
    }

    // Keep beam endpoint arrays in step with the tracking array.
    BeamEmitter(Emitters[0]).BeamEndPoints.Length = Targets.Length;
    BeamEmitter(Emitters[1]).BeamEndPoints.Length = Targets.Length;
}

simulated function UpdateTargets()
{
    local int i;
    local vector Dir;

    if (Targets.Length < 1)
        return;

    for (i = 0; i < Targets.Length; i++)
    {
        if (!Targets[i].bActive)
        {
            BeamEmitter(Emitters[0]).BeamEndPoints[i].Weight = 0;
            BeamEmitter(Emitters[1]).BeamEndPoints[i].Weight = 0;
            continue;
        }

        // Zed connection: retain until the Zed dies.
        if (Targets[i].bPawnTarget)
        {
            if (Targets[i].Vic == None || Pawn(Targets[i].Vic) == None
                || Pawn(Targets[i].Vic).Health <= 0)
            {
                DeactivateTarget(i);

                BeamEmitter(Emitters[0]).BeamEndPoints[i].Weight = 0;
                BeamEmitter(Emitters[1]).BeamEndPoints[i].Weight = 0;
                continue;
            }

            Dir = Normal(Targets[i].Vic.Location - Location) * 300;

            BeamEmitter(Emitters[0]).BeamEndPoints[i].Offset =
                class'BallisticEmitter'.static.VtoRV(
                    Targets[i].Vic.Location, Targets[i].Vic.Location);

            BeamEmitter(Emitters[0]).BeamEndPoints[i].Weight = 1;

            BeamEmitter(Emitters[1]).BeamEndPoints[i].Offset =
                class'BallisticEmitter'.static.VtoRV(
                    Dir + Targets[i].Vic.Location - vect(200,200,100),
                    Dir + Targets[i].Vic.Location + vect(200,200,100));

            BeamEmitter(Emitters[1]).BeamEndPoints[i].Weight = 1;

            if (Targets[i].Flash == None)
            {
                Targets[i].Flash = Spawn(
                    class'Weapon_HVCLightningGun_PlayerEffect',
                    Targets[i].Vic);

                if (Targets[i].Flash != None)
                    Targets[i].Flash.StartSound();
            }

            if (Targets[i].Flash != None)
            {
                Dir = Normal(Location - Targets[i].Vic.Location);

                Targets[i].Flash.SetLocation(
                    Targets[i].Vic.Location
                    + Dir * Targets[i].Vic.CollisionRadius);

                Targets[i].Flash.SetRotation(rotator(Dir));
            }

            continue;
        }

        // Wall connection: expire 0.5 seconds after its last refresh.
        if (Level.TimeSeconds - Targets[i].LastSeenTime > 0.5)
        {
            DeactivateTarget(i);

            BeamEmitter(Emitters[0]).BeamEndPoints[i].Weight = 0;
            BeamEmitter(Emitters[1]).BeamEndPoints[i].Weight = 0;
            continue;
        }

        Dir = Normal(Targets[i].Lure - Location) * 300;

        BeamEmitter(Emitters[0]).BeamEndPoints[i].Offset =
            class'BallisticEmitter'.static.VtoRV(
                Targets[i].Lure, Targets[i].Lure);

        BeamEmitter(Emitters[0]).BeamEndPoints[i].Weight = 1;

        BeamEmitter(Emitters[1]).BeamEndPoints[i].Offset =
            class'BallisticEmitter'.static.VtoRV(
                Dir + Targets[i].Lure - vect(200,200,100),
                Dir + Targets[i].Lure + vect(200,200,100));

        BeamEmitter(Emitters[1]).BeamEndPoints[i].Weight = 1;

        if (Targets[i].Flash == None)
        {
            Targets[i].Flash = Spawn(
                class'Weapon_HVCLightningGun_PlayerEffect');

            if (Targets[i].Flash != None)
                Targets[i].Flash.StartSound();
        }

        if (Targets[i].Flash != None)
        {
            Dir = Normal(Location - Targets[i].Lure);

            Targets[i].Flash.SetLocation(Targets[i].Lure + Dir);
            Targets[i].Flash.SetRotation(rotator(Dir));
        }
    }

    BeamEmitter(Emitters[2]).BeamEndPoints =
        BeamEmitter(Emitters[0]).BeamEndPoints;
}

simulated function bool HasActiveTargets()
{
    local int i;

    for (i = 0; i < Targets.Length; i++)
    {
        if (Targets[i].bActive)
            return true;
    }

    return false;
}

simulated function KillFlashes()
{
    local int i;

    for (i = 0; i < Targets.Length; i++)
    {
        DeactivateTarget(i);

        BeamEmitter(Emitters[0]).BeamEndPoints[i].Weight = 0;
        BeamEmitter(Emitters[1]).BeamEndPoints[i].Weight = 0;
    }
}

simulated function Destroyed()
{
    local int i;

    for (i = 0; i < Targets.Length; i++)
    {
        if (Targets[i].Flash != None)
        {
            Targets[i].Flash.StopSound();
            Targets[i].Flash.Destroy();
            Targets[i].Flash = None;
        }
    }

    Super.Destroyed();
}

defaultproperties
{
     Begin Object Class=BeamEmitter Name=BeamEmitter1
         BeamDistanceRange=(Min=500.000000,Max=500.000000)
         BeamEndPoints(0)=(offset=(Z=(Min=-20.000000,Max=20.000000)),Weight=1.000000)
         BeamEndPoints(1)=(offset=(Y=(Min=-1000.000000,Max=-1000.000000),Z=(Min=-20.000000,Max=20.000000)),Weight=1.000000)
         DetermineEndPointBy=PTEP_OffsetAsAbsolute
         BeamTextureUScale=6.000000
         LowFrequencyNoiseRange=(X=(Min=-30.000000,Max=30.000000),Y=(Min=-30.000000,Max=30.000000),Z=(Min=-30.000000,Max=30.000000))
         LowFrequencyPoints=5
         HighFrequencyNoiseRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Min=-10.000000,Max=10.000000))
         UseBranching=True
         BranchProbability=(Min=0.200000,Max=0.200000)
         BranchEmitter=1
         BranchSpawnAmountRange=(Min=1.000000,Max=1.000000)
         LinkupLifetime=True
         UseColorScale=True
         FadeOut=True
         UseSizeScale=True
         UseRegularSizeScale=False
         ColorScale(0)=(Color=(B=255,G=224,R=192,A=255))
         ColorScale(1)=(RelativeTime=0.428571,Color=(B=255,G=192,R=128,A=255))
         ColorScale(2)=(RelativeTime=1.000000,Color=(B=255,G=128,A=255))
         FadeOutStartTime=0.032000
         MaxParticles=8
         SizeScale(0)=(RelativeSize=1.000000)
         SizeScale(1)=(RelativeTime=0.170000,RelativeSize=0.500000)
         SizeScale(2)=(RelativeTime=1.000000,RelativeSize=0.500000)
         StartSizeRange=(X=(Min=12.000000,Max=20.000000),Y=(Min=12.000000,Max=20.000000),Z=(Min=12.000000,Max=20.000000))
         Texture=Texture'BWKF_Core_T.Effects.HotBolt03aw'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.200000,Max=0.200000)
     End Object
     Emitters(0)=BeamEmitter'Weapon_HVCLightningGun_TrackingZap.BeamEmitter1'

     Begin Object Class=BeamEmitter Name=BeamEmitter0
         BeamDistanceRange=(Min=400.000000,Max=1000.000000)
         BeamEndPoints(0)=(offset=(X=(Max=400.000000),Y=(Max=400.000000),Z=(Min=-200.000000,Max=200.000000)),Weight=1.000000)
         BeamEndPoints(1)=(offset=(X=(Max=400.000000),Y=(Min=-1200.000000,Max=-800.000000),Z=(Min=-200.000000,Max=200.000000)),Weight=1.000000)
         DetermineEndPointBy=PTEP_OffsetAsAbsolute
         LowFrequencyNoiseRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000),Z=(Min=-150.000000,Max=150.000000))
         HighFrequencyNoiseRange=(X=(Min=-30.000000,Max=30.000000),Y=(Min=-30.000000,Max=30.000000),Z=(Min=-30.000000,Max=30.000000))
         NoiseDeterminesEndPoint=True
         FadeOut=True
         RespawnDeadParticles=False
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
         ColorMultiplierRange=(X=(Min=0.500000,Max=0.700000),Y=(Min=0.700000,Max=0.900000))
         MaxParticles=8
         DetailMode=DM_SuperHigh
         StartSizeRange=(X=(Min=8.000000,Max=14.000000),Y=(Min=8.000000,Max=14.000000),Z=(Min=8.000000,Max=14.000000))
         Texture=Texture'BWKF_Core_T.Effects.HotBolt04aw'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.200000,Max=0.200000)
     End Object
     Emitters(1)=BeamEmitter'Weapon_HVCLightningGun_TrackingZap.BeamEmitter0'

     Begin Object Class=BeamEmitter Name=BeamEmitter2
         BeamEndPoints(0)=(offset=(Y=(Min=-1000.000000,Max=-1000.000000)),Weight=1.000000)
         BeamEndPoints(1)=(Weight=1.000000)
         DetermineEndPointBy=PTEP_OffsetAsAbsolute
         FadeOut=True
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
         ColorMultiplierRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.500000,Max=0.500000),Z=(Min=0.750000,Max=0.750000))
         FadeOutStartTime=0.036000
         MaxParticles=3
         DetailMode=DM_High
         StartSizeRange=(X=(Min=40.000000,Max=40.000000),Y=(Min=40.000000,Max=40.000000),Z=(Min=40.000000,Max=40.000000))
         Texture=Texture'BWKF_Core_T.Particles.HotFlareA1'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.200000,Max=0.200000)
     End Object
     Emitters(2)=BeamEmitter'Weapon_HVCLightningGun_TrackingZap.BeamEmitter2'

     bNoDelete=False
}