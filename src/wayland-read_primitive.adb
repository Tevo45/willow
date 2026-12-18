function Wayland.Read_Primitive (S : Stream_Access) return T is
   Value : T;
begin
   T'Read (S, Value);
   return Value;
end Wayland.Read_Primitive;
