with Ada.Streams.Stream_IO; use Ada.Streams.Stream_IO;

generic
   type T is private;
function Wayland.Read_Primitive (S : Stream_Access) return T;
