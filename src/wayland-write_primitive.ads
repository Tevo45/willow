with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;

generic
   type T is private;
procedure Wayland.Write_Primitive (S : Stream_Access; Value : T);
