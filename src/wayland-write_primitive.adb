procedure Wayland.Write_Primitive (S : Stream_Access; Value : T) is
begin
   T'Write (S, Value);
end Wayland.Write_Primitive;
