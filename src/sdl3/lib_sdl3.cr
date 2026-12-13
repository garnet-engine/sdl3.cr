{% if flag?(:win32) %}
  @[Link(lib: "SDL3", dll: "SDL3.dll")]
{% else %}
  @[Link("SDL3")]
{% end %}
lib LibSDL3
  alias Window = Void
  alias Cursor = Void
  alias GLContext = Void*
  alias MetalView = Void*
  alias PropertiesID = UInt32
  alias WindowID = UInt32
  alias KeyboardID = UInt32
  alias MouseID = UInt32
  alias PenID = UInt32
  alias Keycode = UInt32
  alias Scancode = Int32
  alias Keymod = UInt16
  alias MouseButtonFlags = UInt32
  alias PenInputFlags = UInt32
  alias WindowFlags = UInt64
  alias InitFlags = UInt32
  alias EventType = UInt32

  struct Rect
    x : Int32
    y : Int32
    w : Int32
    h : Int32
  end

  struct WindowEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    data1 : Int32
    data2 : Int32
  end

  struct KeyboardEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : KeyboardID
    scancode : Scancode
    key : Keycode
    mod : Keymod
    raw : UInt16
    down : Bool
    repeat : Bool
  end

  struct TextEditingEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    text : LibC::Char*
    start : Int32
    length : Int32
  end

  struct TextInputEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    text : LibC::Char*
  end

  struct MouseMotionEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : MouseID
    state : MouseButtonFlags
    x : Float32
    y : Float32
    xrel : Float32
    yrel : Float32
  end

  struct MouseButtonEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : MouseID
    button : UInt8
    down : Bool
    clicks : UInt8
    padding : UInt8
    x : Float32
    y : Float32
  end

  struct MouseWheelEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : MouseID
    x : Float32
    y : Float32
    direction : UInt32
    mouse_x : Float32
    mouse_y : Float32
    integer_x : Int32
    integer_y : Int32
  end

  struct PenProximityEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : PenID
  end

  struct PenMotionEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : PenID
    pen_state : PenInputFlags
    x : Float32
    y : Float32
  end

  struct PenTouchEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : PenID
    pen_state : PenInputFlags
    x : Float32
    y : Float32
    eraser : Bool
    down : Bool
  end

  struct PenAxisEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    which : PenID
    pen_state : PenInputFlags
    x : Float32
    y : Float32
    axis : Int32
    value : Float32
  end

  struct DropEvent
    type : EventType
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    x : Float32
    y : Float32
    source : LibC::Char*
    data : LibC::Char*
  end

  struct UserEvent
    type : UInt32
    reserved : UInt32
    timestamp : UInt64
    window_id : WindowID
    code : Int32
    data1 : Void*
    data2 : Void*
  end

  union Event
    type : EventType
    window : WindowEvent
    key : KeyboardEvent
    edit : TextEditingEvent
    text : TextInputEvent
    motion : MouseMotionEvent
    button : MouseButtonEvent
    wheel : MouseWheelEvent
    pproximity : PenProximityEvent
    pmotion : PenMotionEvent
    ptouch : PenTouchEvent
    paxis : PenAxisEvent
    drop : DropEvent
    user : UserEvent
    padding : StaticArray(UInt8, 128)
  end

  # Lifecycle & errors
  fun init = SDL_Init(flags : InitFlags) : Bool
  fun init_sub_system = SDL_InitSubSystem(flags : InitFlags) : Bool
  fun quit_sub_system = SDL_QuitSubSystem(flags : InitFlags) : Void
  fun quit = SDL_Quit : Void
  fun get_error = SDL_GetError : LibC::Char*
  fun free = SDL_free(mem : Void*) : Void

  # Window management
  fun create_window = SDL_CreateWindow(title : LibC::Char*, w : Int32, h : Int32, flags : WindowFlags) : Window*
  fun destroy_window = SDL_DestroyWindow(window : Window*) : Void
  fun get_window_id = SDL_GetWindowID(window : Window*) : WindowID
  fun show_window = SDL_ShowWindow(window : Window*) : Bool
  fun hide_window = SDL_HideWindow(window : Window*) : Bool
  fun maximize_window = SDL_MaximizeWindow(window : Window*) : Bool
  fun minimize_window = SDL_MinimizeWindow(window : Window*) : Bool
  fun restore_window = SDL_RestoreWindow(window : Window*) : Bool
  fun set_window_title = SDL_SetWindowTitle(window : Window*, title : LibC::Char*) : Bool
  fun get_window_size = SDL_GetWindowSize(window : Window*, w : Int32*, h : Int32*) : Bool
  fun get_window_size_in_pixels = SDL_GetWindowSizeInPixels(window : Window*, w : Int32*, h : Int32*) : Bool
  fun get_window_display_scale = SDL_GetWindowDisplayScale(window : Window*) : Float32
  fun get_window_flags = SDL_GetWindowFlags(window : Window*) : WindowFlags
  fun set_window_size = SDL_SetWindowSize(window : Window*, w : Int32, h : Int32) : Bool
  fun set_window_minimum_size = SDL_SetWindowMinimumSize(window : Window*, min_w : Int32, min_h : Int32) : Bool
  fun set_window_fullscreen = SDL_SetWindowFullscreen(window : Window*, fullscreen : Bool) : Bool
  fun set_window_bordered = SDL_SetWindowBordered(window : Window*, bordered : Bool) : Bool
  fun set_window_relative_mouse_mode = SDL_SetWindowRelativeMouseMode(window : Window*, enabled : Bool) : Bool
  fun get_window_properties = SDL_GetWindowProperties(window : Window*) : PropertiesID
  fun get_pointer_property = SDL_GetPointerProperty(props : PropertiesID, name : LibC::Char*, default_value : Void*) : Void*

  # Events
  fun poll_event = SDL_PollEvent(event : Event*) : Bool
  fun wait_event_timeout = SDL_WaitEventTimeout(event : Event*, timeout_ms : Int32) : Bool
  fun push_event = SDL_PushEvent(event : Event*) : Bool
  fun register_events = SDL_RegisterEvents(numevents : Int32) : UInt32

  # Keyboard & text input
  fun get_mod_state = SDL_GetModState : Keymod
  fun start_text_input = SDL_StartTextInput(window : Window*) : Bool
  fun stop_text_input = SDL_StopTextInput(window : Window*) : Bool
  fun set_text_input_area = SDL_SetTextInputArea(window : Window*, rect : Rect*, cursor : Int32) : Bool

  # Clipboard & cursors
  fun get_clipboard_text = SDL_GetClipboardText : LibC::Char*
  fun set_clipboard_text = SDL_SetClipboardText(text : LibC::Char*) : Bool
  fun create_system_cursor = SDL_CreateSystemCursor(id : Int32) : Cursor*
  fun set_cursor = SDL_SetCursor(cursor : Cursor*) : Bool
  fun destroy_cursor = SDL_DestroyCursor(cursor : Cursor*) : Void
  fun show_cursor = SDL_ShowCursor : Bool
  fun hide_cursor = SDL_HideCursor : Bool

  # OpenGL
  fun gl_set_attribute = SDL_GL_SetAttribute(attr : Int32, value : Int32) : Bool
  fun gl_create_context = SDL_GL_CreateContext(window : Window*) : GLContext
  fun gl_destroy_context = SDL_GL_DestroyContext(context : GLContext) : Bool
  fun gl_make_current = SDL_GL_MakeCurrent(window : Window*, context : GLContext) : Bool
  fun gl_swap_window = SDL_GL_SwapWindow(window : Window*) : Bool
  fun gl_set_swap_interval = SDL_GL_SetSwapInterval(interval : Int32) : Bool

  # Metal
  fun metal_create_view = SDL_Metal_CreateView(window : Window*) : MetalView
  fun metal_destroy_view = SDL_Metal_DestroyView(view : MetalView) : Void
  fun metal_get_layer = SDL_Metal_GetLayer(view : MetalView) : Void*

  # Vulkan
  fun vulkan_get_instance_extensions = SDL_Vulkan_GetInstanceExtensions(count : UInt32*) : LibC::Char**
  fun vulkan_create_surface = SDL_Vulkan_CreateSurface(window : Window*, instance : Void*, allocator : Void*, surface : UInt64*) : Bool
end
