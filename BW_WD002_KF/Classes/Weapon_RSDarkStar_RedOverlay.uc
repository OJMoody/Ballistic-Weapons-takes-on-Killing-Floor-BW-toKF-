class Weapon_RSDarkStar_RedOverlay extends HudOverlay;

var float FadeAlpha;
var float FadeStartAlpha;
var float FadeStartTime;
var bool bFadingOut;

var const float FadeInTime;
var const float FadeOutTime;
var const float MaximumAlpha;


//=============================================================================
// FADE CONTROL
//=============================================================================

simulated function BeginFadeIn()
{
    bFadingOut = false;

    FadeAlpha = 0.0;
    FadeStartAlpha = 0.0;
    FadeStartTime = Level.TimeSeconds;

    SetTimer(0.05, true);
}

simulated function BeginFadeOut()
{
    if (FadeAlpha <= 0.0)
    {
        Destroy();
        return;
    }

    bFadingOut = true;

    FadeStartAlpha = FadeAlpha;
    FadeStartTime = Level.TimeSeconds;

    SetTimer(0.05, true);
}


//=============================================================================
// FADE UPDATE
//=============================================================================

simulated event Timer()
{
    local float Alpha;

    if (bFadingOut)
    {
        Alpha = 1.0 -
            ((Level.TimeSeconds - FadeStartTime) / FadeOutTime);

        FadeAlpha = FadeStartAlpha * FClamp(Alpha, 0.0, 1.0);

        if (Alpha <= 0.0)
        {
            FadeAlpha = 0.0;
            SetTimer(0.0, false);
            Destroy();
        }
    }
    else
    {
        Alpha = (Level.TimeSeconds - FadeStartTime) / FadeInTime;

        FadeAlpha = MaximumAlpha * FClamp(Alpha, 0.0, 1.0);

        if (Alpha >= 1.0)
        {
            FadeAlpha = MaximumAlpha;
            SetTimer(0.0, false);
        }
    }
}


//=============================================================================
// HUD RENDERING
//=============================================================================

simulated function Render(Canvas C)
{
    local color OldDrawColor;
    local byte OldStyle;

    if (FadeAlpha <= 0.5)
        return;

    OldDrawColor = C.DrawColor;
    OldStyle = C.Style;

    C.Style = ERenderStyle.STY_Alpha;

	C.DrawColor.R = 255;
	C.DrawColor.G = 0;
	C.DrawColor.B = 0;
	C.DrawColor.A = Clamp(int(FadeAlpha), 0, 255);

	C.SetPos(0, 0);

    C.DrawTile(
        Texture'Engine.WhiteTexture',
        C.ClipX,
        C.ClipY,
        0,
        0,
        4,
        4
    );

    C.DrawColor = OldDrawColor;
    C.Style = OldStyle;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bHidden=True

    FadeInTime=0.500000
    FadeOutTime=1.000000
    MaximumAlpha=100.000000
}