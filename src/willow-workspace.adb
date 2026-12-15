with Ada.Text_IO;

package body Willow.Workspace is
   function Make return Workspace is
   begin
      return
        (Mode    => (Kind => Still),
         Windows => Window_Lists.Empty_List,
         Camera  => (Zoom => 1.0, others => <>));
   end Make;

   function Rectangle_For (V1, V2 : Raylib.Vector2) return Raylib.Rectangle is
      X : Float := Float'Min (V1.X, V2.X);
      Y : Float := Float'Min (V1.Y, V2.Y);
   begin
      return
        (X      => X,
         Y      => Y,
         Width  => Float'Max (V1.X, V2.X) - X,
         Height => Float'Max (V1.Y, V2.Y) - Y);
   end Rectangle_For;

   procedure Commit_Window (W : in out Workspace; Bounds : Raylib.Rectangle) is
      use Ada.Text_IO;
   begin
      Put_Line ("Creating window!");
      W.Windows.Append (Make (Bounds, "Window " & Integer'Image (Integer (W.Windows.Length) + 1)));
   end Commit_Window;

   function Is_Beyond_Minimum_Size (Bounds : Raylib.Rectangle) return Boolean is
   begin
      return Bounds.Width > 16.0 and Bounds.Height > 16.0;
   end Is_Beyond_Minimum_Size;

   procedure Process (W : in out Workspace) is
   begin
      case W.Mode.Kind is
         when Still =>
            if Raylib.Is_Mouse_Button_Pressed (Raylib.Right) then
               W.Mode := (Kind => Dragging, Drag_Start => Raylib.Get_Mouse_Position);
            end if;

         when Dragging =>
            if Raylib.Is_Mouse_Button_Pressed (Raylib.Left) then
               W.Mode := (Kind => Still);
            elsif not Raylib.Is_Mouse_Button_Down (Raylib.Right) then
               declare
                  Bounds : Raylib.Rectangle := Rectangle_For (W.Mode.Drag_Start, Raylib.Get_Mouse_Position);
               begin
                  if Is_Beyond_Minimum_Size (Bounds) then
                     Commit_Window (W, Bounds);
                  end if;

                  W.Mode := (Kind => Still);
               end;
            end if;
      end case;
   end Process;

   -- TODO: window actions (move, resize)
   -- TODO: scrolling workspace
   -- TODO: window hit-testing

   procedure Render (W : Workspace) is
   begin
      Raylib.Clear_Background (Raylib.Colors.White);

      Raylib.Begin_Mode_2D (W.Camera);

      for Window of W.Windows loop
         Render (Window);
      end loop;

      case W.Mode.Kind is
         when Dragging =>
            declare
               Bounds : Raylib.Rectangle := Rectangle_For (W.Mode.Drag_Start, Raylib.Get_Mouse_Position);
            begin
               Raylib.Draw_Rectangle_Lines_Ex (Bounds, 1.0, Raylib.Colors.Black);
            end;

         when others =>
            null;
      end case;

      Raylib.End_Mode_2D;
   end Render;
end Willow.Workspace;
