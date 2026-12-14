package body Willow.Window is
   function Make (Bounds : Raylib.Rectangle; Name : String) return Window is
   begin
      return (Bounds => Bounds, Name => To_Unbounded_String (Name));
   end Make;

   procedure Process (W : in out Window) is
   begin
      null;
   end Process;

   function Shadow_Bounds (Bounds : Raylib.Rectangle) return Raylib.Rectangle is
   begin
      return (Bounds.X + 4.0, Bounds.Y + 4.0, Bounds.Width, Bounds.Height);
   end Shadow_Bounds;

   procedure Render (W : Window) is
   begin
      Raylib.Draw_Rectangle_Rec (Shadow_Bounds (W.Bounds), (0, 0, 0, 32));
      Raylib.Draw_Rectangle_Rec (W.Bounds, Raylib.Colors.Red);
      Raylib.Draw_Text (To_String (W.Name), Integer (W.Bounds.X) + 4, Integer (W.Bounds.Y) + 4, 16, Raylib.Colors.Black);
      Raylib.Draw_Rectangle_Lines_Ex (W.Bounds, 1.0, Raylib.Colors.Black);
   end Render;
end Willow.Window;
