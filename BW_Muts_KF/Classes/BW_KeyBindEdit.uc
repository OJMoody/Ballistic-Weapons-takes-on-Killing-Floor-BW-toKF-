class BW_KeyBindEdit extends GUIEditBox
    dependsOn(Interactions);

//=============================================================================
// VARIABLES
//=============================================================================

var byte KeyCode;
var string KeyStr;
var bool bCapturing;

delegate OnKeyChanged(GUIComponent Sender);

//=============================================================================
// MOUSE INPUT FILTER
//=============================================================================

function bool IsMouseKey(byte Key)
{
    // Left, right and middle mouse buttons.
    if (Key == 1 || Key == 2 || Key == 4)
        return true;

    // Additional mouse buttons.
    if (Key >= 21 && Key <= 25)
        return true;

    // Mouse wheel.
    if (Key == 236 || Key == 237)
        return true;

    return false;
}

//=============================================================================
// INPUT
//=============================================================================

function bool MouseClick(GUIComponent Sender)
{
    bCapturing = true;
    SetText("Press a key...");
    return true;
}

function bool InternalOnKeyType(out byte Key, optional string Unicode)
{
    if (bCapturing)
        return true;

    return false;
}

function bool InternalOnKeyEvent(out byte Key, out byte State, float Delta)
{
    if (!bCapturing)
        return false;

    if (State != 1)
        return true;

    // Ignore mouse input and continue waiting for a keyboard key.
    if (IsMouseKey(Key))
        return true;

    SetKey(Key);

    bCapturing = false;
    OnKeyChanged(self);

    return true;
}

//=============================================================================
// KEY ASSIGNMENT
//=============================================================================

function SetKey(byte NewKey)
{
    KeyCode = NewKey;

    if (KeyCode == 0)
        KeyStr = "";
    else
        KeyStr = class'Engine.Interactions'.static.GetFriendlyName(EInputKey(KeyCode));

    if (KeyStr == "Unknown")
    {
        KeyCode = 0;
        KeyStr = "";
    }

    if (KeyStr == "")
        SetText("None");
    else
        SetText(KeyStr);
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bCaptureMouse=True
    OnClick=MouseClick
    OnKeyEvent=InternalOnKeyEvent
    OnKeyType=InternalOnKeyType
}