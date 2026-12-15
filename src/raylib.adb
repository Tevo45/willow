with Interfaces.C.Strings; use Interfaces.C.Strings;


package body Raylib is
   pragma Linker_Options ("-lraylib");

   function "+" (L, R : Vector2) return Vector2 is
   begin
      return (X => L.X + R.X, Y => L.Y + R.Y);
   end "+";

   function "-" (L, R : Vector2) return Vector2 is
   begin
      return (X => L.X - R.X, Y => L.Y - R.Y);
   end "-";

   function "-" (V : Vector2) return Vector2 is
   begin
      return (X => -V.X, Y => -V.Y);
   end "-";

   procedure Init_Window (Width : Integer; Height : Integer; Title : String) is
      procedure InitWindow (width : int; height : int; title : chars_ptr)
        with Import => True, Convention => C, External_Name => "InitWindow";

      Title_Ptr : chars_ptr := New_String (Title);
   begin
      InitWindow (int (Width), int (Height), Title_Ptr);
      Free (Title_Ptr);
   end;

   function Window_Should_Close return Boolean is
      function WindowShouldClose return C_bool
        with Import => True, Convention => C, External_Name => "WindowShouldClose";
   begin
      return Boolean (WindowShouldClose);
   end Window_Should_Close;

   procedure Draw_Text
     (Text      : String;
      X         : Integer;
      Y         : Integer;
      Font_Size : Integer;
      C         : Color)
   is
      procedure DrawText (text : chars_ptr; posX : int; posY : int; fontSize : int; c : Color)
        with Import => True, Convention => C, External_Name => "DrawText";

      Text_Ptr : chars_ptr := New_String (Text);
   begin
      DrawText (Text_Ptr, int (X), int (Y), int (Font_Size), C);
      Free (Text_Ptr);
   end Draw_Text;

   function Is_Mouse_Button_Pressed (Button : Mouse_Button) return Boolean is
      function IsMouseButtonPressed (button : Mouse_Button) return C_bool
        with Import => True, Convention => C, External_Name => "IsMouseButtonPressed";
   begin
      return Boolean (IsMouseButtonPressed (Button));
   end Is_Mouse_Button_Pressed;

   function Is_Mouse_Button_Down (Button : Mouse_Button) return Boolean is
      function IsMouseButtonDown (button : Mouse_Button) return C_bool
        with Import => True, Convention => C, External_Name => "IsMouseButtonDown";
   begin
      return Boolean (IsMouseButtonDown (Button));
   end Is_Mouse_Button_Down;
end Raylib;
