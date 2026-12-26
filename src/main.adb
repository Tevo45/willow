with Ada.Text_IO;

with Raylib;

with Wayland.Protocol;
with Wayland.Client;
with Wayland.Protocol.Client.Wayland;

with Willow.Workspace;

procedure Main is
   use Ada.Text_IO;

   procedure Test_Wayland is
      use Wayland.Client;
      use Wayland.Protocol;

      Owner  : Wayland_Stream_Owner := Connect;
      Stream : Wayland_Stream_Access renames Owner.Value;
   begin
      Stream.Trace := False;

      declare
         Display_Ref : Object_Arc.Arc := Make_Display (Stream);
         Display     : Client_Display renames Client_Display (Display_Ref.Value.all);

         Registry_Ref : Object_Arc.Arc := Make_Registry (Stream);
      begin
         Display.Get_Registry (Object_Id (2));
         loop
            Process (Stream);
         end loop;
      end;
   end Test_Wayland;

   procedure Test_Window_Management is
      use Willow.Workspace;

      W : Workspace := Make;
   begin
      Raylib.Init_Window (1280, 720, "Willow!");

      while not Raylib.Window_Should_Close loop
         Process (W);

         Raylib.Begin_Drawing;
         Render (W);
         Raylib.End_Drawing;
      end loop;

      Raylib.Close_Window;
   end Test_Window_Management;
begin
   Put_Line ("Trying my best!");

   Test_Wayland;
   Test_Window_Management;
end Main;
