with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;

with Raylib;

package Willow.Window is
   type Window is record
      Bounds : Raylib.Rectangle;
      Name : Unbounded_String;
   end record;

   function Make (Bounds : Raylib.Rectangle; Name : String) return Window;

   procedure Process (W : in out Window);
   procedure Render (W : Window);
end Willow.Window;
