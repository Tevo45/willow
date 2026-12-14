package body Willow.Window is
   function Make (Bounds : Raylib.Rectangle) return Window is
   begin
      return (Bounds => Bounds);
   end Make;

   procedure Process (W : in out Window) is
   begin
      null;
   end Process;

   procedure Render (W : Window) is
   begin
      Raylib.Draw_Rectangle_Rec (W.Bounds, Raylib.Colors.Red);
   end Render;
end Willow.Window;
