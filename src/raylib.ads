with Interfaces.C; use Interfaces.C;

package Raylib is
   type Byte is mod 2**8;

   type Color is record
      R, G, B, A : Byte;
   end record
     with Convention => C_Pass_By_Copy;

   package Colors is
      White : constant Color := (255, 255, 255, 255);
      Black : constant Color := (0,   0,   0,   255);
      Red   : constant Color := (230, 41,  55,  255);
   end Colors;

   type Vector2 is record
      X, Y : Float;
   end record
     with Convention => C_Pass_By_Copy;

   function "+" (L, R : Vector2) return Vector2;
   function "-" (L, R : Vector2) return Vector2;
   function "-" (V : Vector2) return Vector2;

   type Rectangle is record
      X, Y, Width, Height : Float;
   end record
     with Convention => C_Pass_By_Copy;

   type Mouse_Button is (Left, Right, Middle, Side, Extra, Forward, Back)
     with Convention => C, Size => Integer'Size;

   for Mouse_Button use
     (Left    => 0,
      Right   => 1,
      Middle  => 2,
      Side    => 3,
      Extra   => 4,
      Forward => 5,
      Back    => 6);

   type Camera2D is record
      Offset, Target : Vector2;
      Rotation, Zoom : Float;
   end record
     with Convention => C_Pass_By_Copy;

   procedure Init_Window (Width : Integer; Height : Integer; Title : String);

   procedure Close_Window
     with Import => True, Convention => C, External_Name => "CloseWindow";

   function Window_Should_Close return Boolean;

   procedure Begin_Drawing
     with Import => True, Convention => C, External_Name => "BeginDrawing";

   procedure End_Drawing
     with Import => True, Convention => C, External_Name => "EndDrawing";

   procedure Clear_Background (C : Color)
     with Import => True, Convention => C, External_Name => "ClearBackground";

   procedure Draw_Text
     (Text      : String;
      X         : Integer;
      Y         : Integer;
      Font_Size : Integer;
      C         : Color);

   function Get_Mouse_Position return Vector2
     with Import => True, Convention => C, External_Name => "GetMousePosition";

   function Is_Mouse_Button_Pressed (Button : Mouse_Button) return Boolean;
   function Is_Mouse_Button_Down (Button : Mouse_Button) return Boolean;

   procedure Draw_Circle_V (Center : Vector2; Radius : Float; C : Color)
     with Import => True, Convention => C, External_Name => "DrawCircleV";

   procedure Draw_Rectangle_V (Position, Size : Vector2; C : Color)
     with Import => True, Convention => C, External_Name => "DrawRectangleV";

   procedure Draw_Rectangle_Rec (R : Rectangle; C : Color)
     with Import => True, Convention => C, External_Name => "DrawRectangleRec";

   procedure Draw_Rectangle_Lines_Ex (R : Rectangle; Thickness : Float; C : Color)
     with Import => True, Convention => C, External_Name => "DrawRectangleLinesEx";

   procedure Begin_Mode_2D (Camera : Camera2D)
     with Import => True, Convention => C, External_Name => "BeginMode2D";

   procedure End_Mode_2D
     with Import => True, Convention => C, External_Name => "EndMode2D";
end Raylib;
