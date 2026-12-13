require "./sdl3/lib_sdl3"

module SDL3
  class Error < Exception
    def self.last(context : String? = nil) : self
      ptr = LibSDL3.get_error
      msg = ptr.null? ? "SDL3 error" : String.new(ptr)
      msg = "#{context}: #{msg}" if context && !context.empty?
      new(msg)
    end
  end

  @[Flags]
  enum InitFlags : UInt32
    Audio    = 0x0000_0010_u32
    Video    = 0x0000_0020_u32
    Joystick = 0x0000_0200_u32
    Haptic   = 0x0000_1000_u32
    Gamepad  = 0x0000_2000_u32
    Events   = 0x0000_4000_u32
    Sensor   = 0x0000_8000_u32
  end

  @[Flags]
  enum WindowFlags : UInt64
    Fullscreen        = 0x0000_0000_0000_0001_u64
    OpenGL            = 0x0000_0000_0000_0002_u64
    Occluded          = 0x0000_0000_0000_0004_u64
    Hidden            = 0x0000_0000_0000_0008_u64
    Borderless        = 0x0000_0000_0000_0010_u64
    Resizable         = 0x0000_0000_0000_0020_u64
    Minimized         = 0x0000_0000_0000_0040_u64
    Maximized         = 0x0000_0000_0000_0080_u64
    MouseGrabbed      = 0x0000_0000_0000_0100_u64
    InputFocus        = 0x0000_0000_0000_0200_u64
    MouseFocus        = 0x0000_0000_0000_0400_u64
    HighPixelDensity  = 0x0000_0000_0000_2000_u64
    MouseRelativeMode = 0x0000_0000_0000_8000_u64
    Vulkan            = 0x0000_0000_1000_0000_u64
    Metal             = 0x0000_0000_2000_0000_u64
  end

  enum SystemCursor : Int32
    Default    =  0
    Text       =  1
    Wait       =  2
    Crosshair  =  3
    Progress   =  4
    NwseResize =  5
    NeswResize =  6
    EwResize   =  7
    NsResize   =  8
    Move       =  9
    NotAllowed = 10
    Pointer    = 11
  end

  enum GLAttr : Int32
    RedSize             =  0
    GreenSize           =  1
    BlueSize            =  2
    AlphaSize           =  3
    DoubleBuffer        =  5
    DepthSize           =  6
    StencilSize         =  7
    ContextMajorVersion = 17
    ContextMinorVersion = 18
    ContextFlags        = 19
    ContextProfileMask  = 20
  end

  GL_CONTEXT_PROFILE_CORE        = 0x0001
  GL_CONTEXT_FORWARD_COMPAT_FLAG = 0x0002

  enum PenAxis : Int32
    Pressure = 0
    XTilt    = 1
    YTilt    = 2
    Distance = 3
    Rotation = 4
  end

  PEN_INPUT_ERASER_TIP = 1_u32 << 30
  PEN_INPUT_IN_PROX    = 1_u32 << 31

  @[Flags]
  enum Keymod : UInt16
    LShift = 0x0001_u16
    RShift = 0x0002_u16
    LCtrl  = 0x0040_u16
    RCtrl  = 0x0080_u16
    LAlt   = 0x0100_u16
    RAlt   = 0x0200_u16
    LGui   = 0x0400_u16
    RGui   = 0x0800_u16
    Num    = 0x1000_u16
    Caps   = 0x2000_u16
  end

  module EventType
    QUIT                      = 0x0100_u32
    WINDOW_SHOWN              = 0x0202_u32
    WINDOW_HIDDEN             = 0x0203_u32
    WINDOW_EXPOSED            = 0x0204_u32
    WINDOW_MOVED              = 0x0205_u32
    WINDOW_RESIZED            = 0x0206_u32
    WINDOW_PIXEL_SIZE_CHANGED = 0x0207_u32
    WINDOW_METAL_VIEW_RESIZED = 0x0208_u32
    WINDOW_MINIMIZED          = 0x0209_u32
    WINDOW_MAXIMIZED          = 0x020A_u32
    WINDOW_RESTORED           = 0x020B_u32
    WINDOW_MOUSE_ENTER        = 0x020C_u32
    WINDOW_MOUSE_LEAVE        = 0x020D_u32
    WINDOW_FOCUS_GAINED       = 0x020E_u32
    WINDOW_FOCUS_LOST         = 0x020F_u32
    WINDOW_CLOSE_REQUESTED    = 0x0210_u32
    KEY_DOWN                  = 0x0300_u32
    KEY_UP                    = 0x0301_u32
    TEXT_EDITING              = 0x0302_u32
    TEXT_INPUT                = 0x0303_u32
    MOUSE_MOTION              = 0x0400_u32
    MOUSE_BUTTON_DOWN         = 0x0401_u32
    MOUSE_BUTTON_UP           = 0x0402_u32
    MOUSE_WHEEL               = 0x0403_u32
    DROP_FILE                 = 0x1000_u32
    DROP_BEGIN                = 0x1002_u32
    DROP_COMPLETE             = 0x1003_u32
    DROP_POSITION             = 0x1004_u32
    PEN_PROXIMITY_IN          = 0x1300_u32
    PEN_PROXIMITY_OUT         = 0x1301_u32
    PEN_DOWN                  = 0x1302_u32
    PEN_UP                    = 0x1303_u32
    PEN_MOTION                = 0x1306_u32
    PEN_AXIS                  = 0x1307_u32
    USER                      = 0x8000_u32
  end

  MOUSEWHEEL_FLIPPED = 1_u32

  PROP_WINDOW_COCOA_WINDOW   = "SDL.window.cocoa.window"
  PROP_WINDOW_WIN32_HWND     = "SDL.window.win32.hwnd"
  PROP_WINDOW_WIN32_INSTANCE = "SDL.window.win32.instance"
  PROP_WINDOW_WAYLAND_DISP   = "SDL.window.wayland.display"
  PROP_WINDOW_WAYLAND_SURF   = "SDL.window.wayland.surface"

  # Initializes SDL3 subsystems for the duration of the block.
  def self.run(flags : InitFlags = InitFlags::Video | InitFlags::Events, &)
    raise Error.last("SDL_Init") unless LibSDL3.init_sub_system(flags.value)
    begin
      yield
    ensure
      LibSDL3.quit_sub_system(flags.value)
    end
  end

  def self.register_events(count : Int32 = 1) : UInt32
    first = LibSDL3.register_events(count)
    raise Error.last("SDL_RegisterEvents") if first == UInt32::MAX
    first
  end

  def self.push_user_event(event_type : UInt32, window_id : UInt32 = 0_u32, code : Int32 = 0) : Bool
    ev = LibSDL3::Event.new
    ev.user = LibSDL3::UserEvent.new(
      type: event_type,
      reserved: 0_u32,
      timestamp: 0_u64,
      window_id: window_id,
      code: code,
      data1: Pointer(Void).null,
      data2: Pointer(Void).null,
    )
    LibSDL3.push_event(pointerof(ev))
  end

  def self.poll_event : LibSDL3::Event?
    ev = uninitialized LibSDL3::Event
    LibSDL3.poll_event(pointerof(ev)) ? ev : nil
  end

  def self.wait_event_timeout(timeout : Time::Span) : LibSDL3::Event?
    ms = timeout.total_milliseconds.round.to_i.clamp(0, Int32::MAX)
    ev = uninitialized LibSDL3::Event
    LibSDL3.wait_event_timeout(pointerof(ev), ms) ? ev : nil
  end

  def self.mod_state : Keymod
    Keymod.new(LibSDL3.get_mod_state)
  end

  def self.clipboard : String?
    ptr = LibSDL3.get_clipboard_text
    return if ptr.null?
    begin
      text = String.new(ptr)
      text.empty? ? nil : text
    ensure
      LibSDL3.free(ptr.as(Void*))
    end
  end

  def self.clipboard=(text : String) : String
    LibSDL3.set_clipboard_text(text)
    text
  end

  def self.gl_set_attribute(attr : GLAttr, value : Int32) : Nil
    raise Error.last("SDL_GL_SetAttribute") unless LibSDL3.gl_set_attribute(attr.value, value)
  end

  def self.vulkan_instance_extensions : Array(String)
    count = 0_u32
    raw = LibSDL3.vulkan_get_instance_extensions(pointerof(count))
    return [] of String if raw.null? || count == 0
    Array(String).new(count.to_i) { |i| String.new(raw[i]) }
  end

  class Cursor
    @handle : LibSDL3::Cursor*
    @closed = false

    def initialize(kind : SystemCursor)
      @handle = LibSDL3.create_system_cursor(kind.value)
      raise Error.last("SDL_CreateSystemCursor") if @handle.null?
    end

    def apply : Nil
      LibSDL3.set_cursor(@handle) unless @closed
    end

    def close : Nil
      return if @closed
      @closed = true
      LibSDL3.destroy_cursor(@handle) unless @handle.null?
      @handle = Pointer(LibSDL3::Cursor).null
    end
  end

  class MetalView
    @handle : LibSDL3::MetalView
    @closed = false

    def initialize(window : Window)
      @handle = LibSDL3.metal_create_view(window.to_unsafe)
      raise Error.last("SDL_Metal_CreateView") if @handle.null?
    end

    def layer : Void*
      return Pointer(Void).null if @closed
      LibSDL3.metal_get_layer(@handle)
    end

    def close : Nil
      return if @closed
      @closed = true
      LibSDL3.metal_destroy_view(@handle) unless @handle.null?
      @handle = Pointer(Void).null
    end
  end

  class GLContext
    @handle : LibSDL3::GLContext
    @closed = false

    def initialize(window : Window)
      @handle = LibSDL3.gl_create_context(window.to_unsafe)
      raise Error.last("SDL_GL_CreateContext") if @handle.null?
    end

    def make_current(window : Window) : Nil
      raise Error.last("SDL_GL_MakeCurrent") unless LibSDL3.gl_make_current(window.to_unsafe, @handle)
    end

    def self.detach(window : Window) : Nil
      LibSDL3.gl_make_current(window.to_unsafe, Pointer(Void).null)
    end

    def self.swap_interval=(interval : Int32) : Int32
      LibSDL3.gl_set_swap_interval(interval)
      interval
    end

    def close : Nil
      return if @closed
      @closed = true
      LibSDL3.gl_destroy_context(@handle) unless @handle.null?
      @handle = Pointer(Void).null
    end
  end

  class Window
    @handle : LibSDL3::Window*
    @closed = false

    def initialize(title : String, width : Int32, height : Int32, flags : WindowFlags = WindowFlags::Resizable)
      @handle = LibSDL3.create_window(title, width, height, flags.value)
      raise Error.last("SDL_CreateWindow") if @handle.null?
    end

    def to_unsafe : LibSDL3::Window*
      @handle
    end

    def id : UInt32
      return 0_u32 if @closed
      LibSDL3.get_window_id(@handle)
    end

    def closed? : Bool
      @closed
    end

    def show : Nil
      LibSDL3.show_window(@handle) unless @closed
    end

    def hide : Nil
      LibSDL3.hide_window(@handle) unless @closed
    end

    def maximize : Nil
      LibSDL3.maximize_window(@handle) unless @closed
    end

    def minimize : Nil
      LibSDL3.minimize_window(@handle) unless @closed
    end

    def restore : Nil
      LibSDL3.restore_window(@handle) unless @closed
    end

    def title=(title : String) : String
      LibSDL3.set_window_title(@handle, title) unless @closed
      title
    end

    def size : Tuple(Int32, Int32)
      return {0, 0} if @closed
      w = 0
      h = 0
      LibSDL3.get_window_size(@handle, pointerof(w), pointerof(h))
      {w, h}
    end

    def size_in_pixels : Tuple(Int32, Int32)
      return {0, 0} if @closed
      w = 0
      h = 0
      LibSDL3.get_window_size_in_pixels(@handle, pointerof(w), pointerof(h))
      {w, h}
    end

    def display_scale : Float32
      return 1_f32 if @closed
      scale = LibSDL3.get_window_display_scale(@handle)
      scale > 0_f32 ? scale : 1_f32
    end

    def flags : WindowFlags
      return WindowFlags::None if @closed
      WindowFlags.new(LibSDL3.get_window_flags(@handle))
    end

    def size=(dims : Tuple(Int32, Int32)) : Tuple(Int32, Int32)
      LibSDL3.set_window_size(@handle, dims[0], dims[1]) unless @closed
      dims
    end

    def min_size=(dims : Tuple(Int32, Int32)?) : Tuple(Int32, Int32)?
      unless @closed
        LibSDL3.set_window_minimum_size(@handle, dims.try(&.[0]) || 0, dims.try(&.[1]) || 0)
      end
      dims
    end

    def fullscreen=(enabled : Bool) : Bool
      LibSDL3.set_window_fullscreen(@handle, enabled) unless @closed
      enabled
    end

    def bordered=(enabled : Bool) : Bool
      LibSDL3.set_window_bordered(@handle, enabled) unless @closed
      enabled
    end

    def relative_mouse_mode=(enabled : Bool) : Bool
      LibSDL3.set_window_relative_mouse_mode(@handle, enabled) unless @closed
      enabled
    end

    def start_text_input : Nil
      LibSDL3.start_text_input(@handle) unless @closed
    end

    def stop_text_input : Nil
      LibSDL3.stop_text_input(@handle) unless @closed
    end

    def text_input_area=(rect : Tuple(Int32, Int32, Int32, Int32)?) : Nil
      return if @closed
      if r = rect
        c_rect = LibSDL3::Rect.new(x: r[0], y: r[1], w: r[2], h: r[3])
        LibSDL3.set_text_input_area(@handle, pointerof(c_rect), 0)
      else
        LibSDL3.set_text_input_area(@handle, Pointer(LibSDL3::Rect).null, 0)
      end
    end

    def swap_gl_buffers : Nil
      raise Error.last("SDL_GL_SwapWindow") unless LibSDL3.gl_swap_window(@handle)
    end

    def pointer_property(name : String) : Void*
      return Pointer(Void).null if @closed
      props = LibSDL3.get_window_properties(@handle)
      return Pointer(Void).null if props == 0
      LibSDL3.get_pointer_property(props, name, Pointer(Void).null)
    end

    def create_vulkan_surface(instance : Void*) : UInt64
      surface = 0_u64
      unless LibSDL3.vulkan_create_surface(@handle, instance, Pointer(Void).null, pointerof(surface))
        raise Error.last("SDL_Vulkan_CreateSurface")
      end
      surface
    end

    def close : Nil
      return if @closed
      @closed = true
      LibSDL3.destroy_window(@handle) unless @handle.null?
      @handle = Pointer(LibSDL3::Window).null
    end
  end
end
