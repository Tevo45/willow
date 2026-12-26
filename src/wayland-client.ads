with Wayland.Protocol; use Wayland.Protocol;

with Wayland.Protocol.Client.Wayland;

package Wayland.Client is
   --  Connection utilities

   Connection_Error : exception;

   function Connect (Socket : File_Descriptor) return Wayland_Stream_Owner;
   function Connect (Path : String) return Wayland_Stream_Owner;
   function Connect return Wayland_Stream_Owner;

   --  Display

   type Client_Display is new Wayland.Protocol.Client.Wayland.Wl_Display.Proxy with null record;
   --  type Client_Display_Access is access Client_Display;

   overriding procedure Error
     (Object   : in out Client_Display;
      Registry : Object_Id;
      Code     : Uint;
      Message  : String);

   overriding procedure Delete_Id
     (Object : in out Client_Display;
      Id     : Uint);

   function Make_Display is new Wayland.Protocol.Object_Allocator (Client_Display);

   --  Registry

   type Client_Registry is new Wayland.Protocol.Client.Wayland.Wl_Registry.Proxy with null record;

   overriding procedure Global
     (Object          : in out Client_Registry;
      Name            : Uint;
      Interface_Value : String;
      Version         : Uint);

   overriding procedure Global_Remove (Object : in out Client_Registry; Name : Uint);

   function Make_Registry is new Wayland.Protocol.Object_Allocator (Client_Registry);
end Wayland.Client;
