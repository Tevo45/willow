with Raylib;

package Willow.Window is
   type Window is record
      Bounds : Raylib.Rectangle;
   end record;

   function Make (Bounds : Raylib.Rectangle) return Window;

   procedure Process (W : in out Window);
   procedure Render (W : Window);
end Willow.Window;
