with Ada.Text_IO;

with Raylib;

with Wayland.Protocol;

with Willow.Workspace;

procedure Main is
   use Ada.Text_IO;
   use Willow.Workspace;

   W : Workspace := Make;
begin
   Put_Line ("Trying my best!");
   Raylib.Init_Window (640, 480, "Willow!");

   while not Raylib.Window_Should_Close loop
      Process (W);

      Raylib.Begin_Drawing;
      Render (W);
      Raylib.End_Drawing;
   end loop;

   Raylib.Close_Window;
end Main;
