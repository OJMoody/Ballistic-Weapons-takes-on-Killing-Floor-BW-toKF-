class Weapon_RSDarkStar_FireHit extends DGVEmitter
    placeable;

struct FlameHit
{
    var vector HitLoc;
    var vector HitNorm;
    var float HitTime;
};

var array<FlameHit> FlameHits;
var float KillFlameTime;
var bool bLost, bStarted;


//=============================================================================
// ADD HIT
//=============================================================================

simulated function AddHit(vector Loc, vector Norm, float Time)
{
    FlameHits.Length = FlameHits.Length + 1;

    FlameHits[FlameHits.Length - 1].HitLoc = Loc;
    FlameHits[FlameHits.Length - 1].HitNorm = Norm;
    FlameHits[FlameHits.Length - 1].HitTime = Time;

    KillFlameTime = Time + 0.12;
}


//=============================================================================
// TICK
//=============================================================================

simulated event Tick(float DT)
{
    local int i;

    for (i = 0; i < FlameHits.Length; i++)
    {
        if (Level.TimeSeconds >= FlameHits[i].HitTime)
        {
            SetLocation(FlameHits[i].HitLoc);
            SetRotation(Rotator(FlameHits[i].HitNorm));

            FlameHits.Remove(i, 1);
            i--;

            if (!bStarted)
            {
                Emitters[0].AutomaticInitialSpawning = true;
                Emitters[1].AutomaticInitialSpawning = true;
                Emitters[2].AutomaticInitialSpawning = true;
                Emitters[3].AutomaticInitialSpawning = true;
                Emitters[4].AutomaticInitialSpawning = true;

                bStarted = true;
            }
        }
    }

    if (Level.TimeSeconds >= KillFlameTime)
    {
        bLost = true;
        Kill();
    }

    Super.Tick(DT);

    Emitters[2].StartSpinRange.X.Max = float(Rotation.Yaw) / 65536;
    Emitters[2].StartSpinRange.X.Min = Emitters[2].StartSpinRange.X.Max;

    Emitters[2].StartSpinRange.Y.Max = float(Rotation.Pitch) / 65536;
    Emitters[2].StartSpinRange.Y.Min = Emitters[2].StartSpinRange.Y.Max;

    if (Rotation != OldRotation)
    {
        OldRotation = Rotation;
        AlignVelocity();
    }
}


//=============================================================================
// POST BEGIN PLAY
//=============================================================================

simulated event PostBeginPlay()
{
    Super.PostBeginPlay();

    SetTimer(0.25, true);
    Timer();
}


//=============================================================================
// TIMER
//=============================================================================

simulated event Timer()
{
    if (!Level.GetLocalPlayerController().LineOfSightTo(self))
        Emitters[2].ZTest = true;
    else
        Emitters[2].ZTest = false;
}


//=============================================================================
// ALIGN VELOCITY
//=============================================================================

simulated function AlignVelocity()
{
    local int i;
    local vector X, Y, Z, VMax, VMin;

    GetAxes(Rotation, X, Y, Z);

    for (i = 0; i < Emitters.Length; i++)
    {
        if (DisableDGV.Length > i && DisableDGV[i] != 0)
            continue;

        if (bVerticalZ)
        {
            VMax = X * SVX[i].Max + Y * SVY[i].Max + Vect(0,0,1) * SVZ[i].Max;
            VMin = X * SVX[i].Min + Y * SVY[i].Min + Vect(0,0,1) * SVZ[i].Min;

            if (bYIsSpread)
            {
                VMax = VMax + Z * SVY[i].Max * Abs(X.Z);
                VMin = VMin + Z * SVY[i].Min * Abs(X.Z);
            }
        }
        else
        {
            VMax = X * SVX[i].Max + Y * SVY[i].Max + Z * SVZ[i].Max;
            VMin = X * SVX[i].Min + Y * SVY[i].Min + Z * SVZ[i].Min;
        }

        Emitters[i].StartVelocityRange = VtoRV(VMax, VMin);

        VMax = X * Default.Emitters[i].StartLocationRange.X.Max
             + Y * Default.Emitters[i].StartLocationRange.Y.Max
             + Z * Default.Emitters[i].StartLocationRange.Z.Max;

        VMin = X * Default.Emitters[i].StartLocationRange.X.Min
             + Y * Default.Emitters[i].StartLocationRange.Y.Min
             + Z * Default.Emitters[i].StartLocationRange.Z.Min;

        Emitters[i].StartLocationRange = VtoRV(VMax, VMin);

        Emitters[i].StartLocationOffset =
            X * Default.Emitters[i].StartLocationOffset.X
          + Y * Default.Emitters[i].StartLocationOffset.Y
          + Z * Default.Emitters[i].StartLocationOffset.Z;

        if (SpriteEmitter(Emitters[i]) != None)
        {
            SpriteEmitter(Emitters[i]).ProjectionNormal =
                X * SpriteEmitter(Default.Emitters[i]).ProjectionNormal.X
              + Y * SpriteEmitter(Default.Emitters[i]).ProjectionNormal.Y
              + Z * SpriteEmitter(Default.Emitters[i]).ProjectionNormal.Z;
        }

        if (bModifyLossRange)
        {
            VMax.X = Abs(X.X * Default.Emitters[i].VelocityLossRange.X.Max)
                   + Abs(X.Y * Default.Emitters[i].VelocityLossRange.X.Max)
                   + Abs(X.Z * Default.Emitters[i].VelocityLossRange.X.Max);

            VMax.Y = Abs(Y.X * Default.Emitters[i].VelocityLossRange.Y.Max)
                   + Abs(Y.Y * Default.Emitters[i].VelocityLossRange.Y.Max)
                   + Abs(Y.Z * Default.Emitters[i].VelocityLossRange.Y.Max);

            VMax.Z = Abs(Z.X * Default.Emitters[i].VelocityLossRange.Z.Max)
                   + Abs(Z.Y * Default.Emitters[i].VelocityLossRange.Z.Max)
                   + Abs(Z.Z * Default.Emitters[i].VelocityLossRange.Z.Max);

            VMin.X = Abs(X.X * Default.Emitters[i].VelocityLossRange.X.Min)
                   + Abs(X.Y * Default.Emitters[i].VelocityLossRange.X.Min)
                   + Abs(X.Z * Default.Emitters[i].VelocityLossRange.X.Min);

            VMin.Y = Abs(Y.X * Default.Emitters[i].VelocityLossRange.Y.Min)
                   + Abs(Y.Y * Default.Emitters[i].VelocityLossRange.Y.Min)
                   + Abs(Y.Z * Default.Emitters[i].VelocityLossRange.Y.Min);

            VMin.Z = Abs(Z.X * Default.Emitters[i].VelocityLossRange.Z.Min)
                   + Abs(Z.Y * Default.Emitters[i].VelocityLossRange.Z.Min)
                   + Abs(Z.Z * Default.Emitters[i].VelocityLossRange.Z.Min);

            Emitters[i].VelocityLossRange = VtoRV(VMax, VMin);
        }
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bVerticalZ=False
    bYIsSpread=False

    Begin Object Class=SpriteEmitter Name=SpriteEmitter5
        UseDirectionAs=PTDU_Normal
        ProjectionNormal=(X=1.000000,Z=0.000000)
        FadeOut=True
        FadeIn=True
        SpinParticles=True
        UseSizeScale=True
        UseRegularSizeScale=False
        UniformSize=True
        AutomaticInitialSpawning=False
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
        FadeOutStartTime=0.336000
        FadeInEndTime=0.154000
        MaxParticles=3
        StartLocationOffset=(X=4.000000)
        SpinsPerSecondRange=(X=(Max=0.100000))
        StartSpinRange=(X=(Max=1.000000))
        SizeScale(0)=(RelativeSize=0.250000)
        SizeScale(1)=(RelativeTime=0.340000,RelativeSize=0.600000)
        SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
        StartSizeRange=(X=(Min=200.000000,Max=200.000000),Y=(Min=200.000000,Max=200.000000),Z=(Min=200.000000,Max=200.000000))
        Texture=Texture'BWKF_WD002_RSDS_T.DarkStar.Plasma-B-AlphaAdd'
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=0.700000,Max=0.700000)
        StartVelocityRange=(Y=(Min=-80.000000,Max=80.000000),Z=(Min=-80.000000,Max=80.000000))
    End Object
    Emitters(0)=SpriteEmitter'Weapon_RSDarkStar_FireHit.SpriteEmitter5'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter6
        UseDirectionAs=PTDU_Normal
        ProjectionNormal=(X=1.000000,Z=0.000000)
        UseColorScale=True
        FadeIn=True
        SpinParticles=True
        UseSizeScale=True
        UseRegularSizeScale=False
        UniformSize=True
        AutomaticInitialSpawning=False
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=0.342857,Color=(B=255,G=255,R=255,A=255))
        ColorScale(2)=(RelativeTime=0.878571,Color=(G=24,R=64,A=255))
        ColorScale(3)=(RelativeTime=1.000000,Color=(A=255))
        ColorMultiplierRange=(Z=(Min=0.150000,Max=0.150000))
        FadeOutStartTime=0.700000
        FadeInEndTime=0.161000
        MaxParticles=3
        StartLocationOffset=(X=4.000000)
        AlphaRef=64
        SpinsPerSecondRange=(X=(Max=0.100000))
        StartSpinRange=(X=(Max=1.000000))
        SizeScale(0)=(RelativeSize=0.250000)
        SizeScale(1)=(RelativeTime=0.370000,RelativeSize=0.600000)
        SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
        StartSizeRange=(X=(Min=150.000000,Max=150.000000),Y=(Min=150.000000,Max=150.000000),Z=(Min=150.000000,Max=150.000000))
        Texture=Texture'BWKF_WD002_RSDS_T.DarkStar.Plasma-A-AlphaAdd'
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=0.700000,Max=0.700000)
        StartVelocityRange=(Y=(Min=-100.000000,Max=100.000000),Z=(Min=-100.000000,Max=100.000000))
    End Object
    Emitters(1)=SpriteEmitter'Weapon_RSDarkStar_FireHit.SpriteEmitter6'

    Begin Object Class=MeshEmitter Name=MeshEmitter0
        StaticMesh=StaticMesh'BWKF_Core_SM.Effects.FBlast'
        UseMeshBlendMode=False
        RenderTwoSided=True
        UseParticleColor=True
        FadeOut=True
        FadeIn=True
        SpinParticles=True
        UseSizeScale=True
        UseRegularSizeScale=False
        AutomaticInitialSpawning=False
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.500000,Max=0.500000),Z=(Min=0.250000,Max=0.250000))
        FadeOutStartTime=0.180000
        FadeInEndTime=0.096000
        MaxParticles=3
        StartLocationRange=(Y=(Min=-20.000000,Max=20.000000),Z=(Min=-20.000000,Max=20.000000))
        StartSpinRange=(Z=(Max=1.000000))
        SizeScale(0)=(RelativeSize=0.200000)
        SizeScale(1)=(RelativeTime=0.370000,RelativeSize=0.600000)
        SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
        StartSizeRange=(X=(Max=2.500000),Y=(Max=2.500000),Z=(Max=2.500000))
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=0.350000,Max=0.500000)
        StartVelocityRange=(Y=(Min=-50.000000,Max=50.000000),Z=(Min=-50.000000,Max=50.000000))
    End Object
    Emitters(2)=MeshEmitter'Weapon_RSDarkStar_FireHit.MeshEmitter0'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter0
        UseColorScale=True
        FadeIn=True
        SpinParticles=True
        UseSizeScale=True
        UseRegularSizeScale=False
        UniformSize=True
        AutomaticInitialSpawning=False
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=0.314286,Color=(G=128,R=192,A=255))
        ColorScale(2)=(RelativeTime=0.657143,Color=(R=128,A=255))
        ColorScale(3)=(RelativeTime=1.000000,Color=(A=255))
        FadeOutStartTime=0.500000
        FadeInEndTime=0.045000
        MaxParticles=25
        StartLocationOffset=(X=6.000000)
        StartLocationRange=(Y=(Min=-20.000000,Max=20.000000),Z=(Min=-20.000000,Max=20.000000))
        SphereRadiusRange=(Min=40.000000,Max=40.000000)
        SpinsPerSecondRange=(X=(Max=0.050000))
        StartSpinRange=(X=(Max=1.000000))
        SizeScale(0)=(RelativeSize=0.400000)
        SizeScale(1)=(RelativeTime=0.370000,RelativeSize=0.700000)
        SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
        StartSizeRange=(X=(Min=60.000000,Max=60.000000),Y=(Min=60.000000,Max=60.000000),Z=(Min=60.000000,Max=60.000000))
        Texture=Texture'BWKF_WD002_RSDS_T.DarkStar.Plasma-A-AlphaAdd'
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=0.500000,Max=0.500000)
        StartVelocityRadialRange=(Min=-300.000000,Max=-300.000000)
        GetVelocityDirectionFrom=PTVD_AddRadial
    End Object
    Emitters(3)=SpriteEmitter'Weapon_RSDarkStar_FireHit.SpriteEmitter0'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter1
        UseColorScale=True
        FadeIn=True
        SpinParticles=True
        UseSizeScale=True
        UseRegularSizeScale=False
        UniformSize=True
        AutomaticInitialSpawning=False
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=0.303571,Color=(B=255,G=255,R=255,A=255))
        ColorScale(2)=(RelativeTime=1.000000,Color=(A=255))
        ColorMultiplierRange=(Y=(Min=0.000000,Max=0.000000),Z=(Min=0.500000,Max=0.500000))
        FadeOutStartTime=0.700000
        FadeInEndTime=0.063000
        MaxParticles=2
        StartLocationOffset=(X=20.000000)
        StartLocationRange=(Y=(Min=-30.000000,Max=30.000000),Z=(Min=-30.000000,Max=30.000000))
        StartSpinRange=(X=(Max=1.000000))
        SizeScale(1)=(RelativeTime=0.310000,RelativeSize=0.500000)
        SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
        StartSizeRange=(X=(Min=200.000000,Max=240.000000),Y=(Min=200.000000,Max=240.000000),Z=(Min=200.000000,Max=240.000000))
        Texture=Texture'BWKF_Core_T.Particles.FlareC1'
        SecondsBeforeInactive=0.000000
        LifetimeRange=(Min=0.300000,Max=0.700000)
    End Object
    Emitters(4)=SpriteEmitter'Weapon_RSDarkStar_FireHit.SpriteEmitter1'

    AutoDestroy=True
}