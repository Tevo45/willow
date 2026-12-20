with Wayland.Protocol; use Wayland.Protocol;

package Wayland.Client is
   Connection_Error : exception;

   function Connect (Socket : File_Descriptor) return Wayland_Stream_Owner;
   function Connect (Path : String) return Wayland_Stream_Owner;
   function Connect return Wayland_Stream_Owner;
end Wayland.Client;
