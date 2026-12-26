with Ada.Environment_Variables;
with Ada.Text_IO;

with Interfaces.C.Strings; use Interfaces.C.Strings;

with GNAT.OS_Lib;

package body Wayland.Client is
   use type Wayland.Protocol.File_Descriptor;

   function Connect (Socket : File_Descriptor) return Wayland_Stream_Owner is
   begin
      return Make (Socket, Client_Stream);
   end Connect;

   function Connect (Path : String) return Wayland_Stream_Owner is
      function open_socket (path : chars_ptr) return File_Descriptor
        with Import => True, Convention => C, External_Name => "willow__open_socket";

      Path_Ptr : chars_ptr       := New_String (Path);
      Socket   : File_Descriptor := open_socket (Path_Ptr);
   begin
      Free (Path_Ptr);

      if Socket < 0 then
         raise Connection_Error with GNAT.OS_Lib.Errno_Message (GNAT.OS_Lib.Errno, "Unknown error");
      end if;

      return Connect (Socket);
   end Connect;

   function Connect return Wayland_Stream_Owner is
      package Env renames Ada.Environment_Variables;
   begin
      if Env.Exists ("WAYLAND_SOCKET") then
         return Connect (File_Descriptor'Value (Env.Value ("WAYLAND_SOCKET")));
      end if;

      declare
         Runtime_Dir : String := Env.Value ("XDG_RUNTIME_DIR");
         Display     : String := Env.Value ("WAYLAND_DISPLAY", "wayland-0");
      begin
         return Connect (Runtime_Dir & "/" & Display);
      end;
   end Connect;

   overriding procedure Error
     (Object   : in out Client_Display;
      Registry : Object_Id;
      Code     : Uint;
      Message  : String)
   is
      use Ada.Text_IO;
   begin
      --  TODO
      Put_Line ("Error: " & Message);
   end Error;

   overriding procedure Delete_Id
     (Object : in out Client_Display;
      Id     : Uint)
   is
      use Ada.Text_IO;
   begin
      --  TODO
      Put_Line ("Deleting " & Id'Image);
   end Delete_Id;

   overriding procedure Global
     (Object          : in out Client_Registry;
      Name            : Uint;
      Interface_Value : String;
      Version         : Uint)
   is
      use Ada.Text_IO;
   begin
      --  TODO
      Put_Line ("Received global: name => " & Name'Image & ", interface => " & Interface_Value & ", version => " & Version'Image);
   end Global;

   overriding procedure Global_Remove (Object : in out Client_Registry; Name : Uint) is
      use Ada.Text_IO;
   begin
      Put_Line ("Removing " & Name'Image);
   end Global_Remove;
end Wayland.Client;
