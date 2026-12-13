require "spec"
require "../src/sdl3"

describe SDL3 do
  it "opens a hidden window, queries sizes, pushes a user wakeup event, and closes cleanly" do
    SDL3.run do
      flags = SDL3::WindowFlags::Hidden | SDL3::WindowFlags::Resizable | SDL3::WindowFlags::HighPixelDensity
      window = SDL3::Window.new("SDL3 Spec", 320, 200, flags)
      begin
        window.id.should_not eq 0_u32
        window.title = "Updated Title"
        window.maximize
        window.restore
        window.minimize
        window.restore
        lw, lh = window.size
        lw.should eq 320
        lh.should eq 200
        fb_w, fb_h = window.size_in_pixels
        fb_w.should be >= 320
        fb_h.should be >= 200

        wake_type = SDL3.register_events
        SDL3.push_user_event(wake_type, window.id, 42).should be_true
        received = false
        while ev = SDL3.poll_event
          if ev.type == wake_type
            ev.user.code.should eq 42
            received = true
          end
        end
        received.should be_true
      ensure
        window.close
      end
      window.closed?.should be_true
    end
  end

  {% if flag?(:darwin) %}
    it "creates a CAMetalLayer via SDL3::MetalView on macOS when not using the dummy driver" do
      next if ENV["SDL_VIDEODRIVER"]? == "dummy"
      SDL3.run do
        flags = SDL3::WindowFlags::Hidden | SDL3::WindowFlags::Metal | SDL3::WindowFlags::HighPixelDensity
        window = SDL3::Window.new("SDL3 Metal Spec", 160, 120, flags)
        view = SDL3::MetalView.new(window)
        begin
          view.layer.null?.should be_false
          window.pointer_property(SDL3::PROP_WINDOW_COCOA_WINDOW).null?.should be_false
        ensure
          view.close
          window.close
        end
      end
    end
  {% end %}
end
