with Wayland.Protocol; use Wayland.Protocol;

package Wayland.Client is
   Connection_Error : exception;

   function Connect (Socket : File_Descriptor) return Wayland_Stream_Type;
   function Connect (Path : String) return Wayland_Stream_Type;
   function Connect return Wayland_Stream_Type;
end Wayland.Client;
