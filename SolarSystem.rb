require 'gosu'
require 'rubygems'

GRAVCONST= 0.0000000000667408;
UIX = 4000

module Presets
    US, MINI, THREEBODYPROBLEM = *0..2
end

class Vector2D
    attr_accessor :x, :y;
    def initialize(x,y)
        @x = x
        @y = y
    end

    def add_vector(vector)
        @x += vector.x
        @y += vector.y
    end
end

class CelestialBody
    attr_accessor :mass, :position, :velocity, :name , :acceleration , :coords
    def initialize(mass, position, velocity, name)

        @mass = mass
        @position = position
        @velocity = velocity
        @name  = name
        @coords =  Vector2D.new(@position.x/1e9,@position.y/1e9)
        @acceleration = Vector2D.new(0,0)
    end
end

class SolarSystem
    attr_accessor :bodies, :radius, :time_scale
    def initialize(gravel)
        @bodies = Array.new()
        @radius = gravel
        @time_scale = 3600 * 24
    end

end

def create_solar_system()
    sun = CelestialBody.new(1989000000000000000000000000000.0, Vector2D.new(0,0), Vector2D.new(0,0), "Sun")
    #Mass is kg
    #velocity is m/s
    #position is in m 

    earth = CelestialBody.new(5.972e25, Vector2D.new(-150.4e9,0), Vector2D.new(0,29783),"Earth")
    system = SolarSystem.new(6000)
    system.bodies << sun
    system.bodies << earth
    return system
end

#credit
def sign(num)
    [0,1,-1][num<=>0]
end

class SolarSystemSim < Gosu::Window
    def initialize()
        super(16000,12000, false , 10)
        @sim_radius = 100
        @sim_centre = Vector2D.new(0,0)
        @current_solar_system = create_solar_system()
        @is_paused = true
        @is_playing = false
        @tick = 0
    end

    def button_down(id)
        #puts id
        case id
            #plus(zoom in)
        when 44
            if !@is_paused
                system("start", "",'C:\Users\akira\OneDrive\Desktop\Youtube\Audio\Songs\chill\Where to Walk - Aaron Lieberman.mp3')
            end
            @is_paused = !@is_paused
        end


    end

    def update()
        #puts @current_solar_system.bodies[0].position.x
        check_window_control_inputs
        unless @is_paused
            do_gravity
            update_all_positions
        end
    end

    def check_window_control_inputs()
        if button_down?(46)
            @sim_radius = @sim_radius *0.9
            #puts @sim_radius
        end
            #minus(zoom out)
        if button_down?(45)
            @sim_radius = @sim_radius / 0.9
            #puts @sim_radius
        end
        if button_down?(80)||button_down?(4)
            @sim_centre.x -=0.03*@sim_radius
        end
        if button_down?(79)||button_down?(7)
            @sim_centre.x +=0.03*@sim_radius
        end
        if button_down?(81)||button_down?(22)
            @sim_centre.y +=0.03*@sim_radius
        end
        if button_down?(82)||button_down?(26)
            @sim_centre.y -=0.03*@sim_radius
        end
    end

    def draw()
        Gosu.draw_rect(0,0,80000,80000,Gosu::Color::BLACK)
        draw_ui()
        draw_in_frame()
    end

    def draw_ui
        Gosu.draw_rect(0,0,4000,12000,Gosu::Color::GRAY)
    end

    def draw_buttons


    end

    def draw_in_frame
        i = 0
        while i < @current_solar_system.bodies.length
            pos = make_coords_gosu(@current_solar_system.bodies[i].coords)
            #puts ((Math.log(@current_solar_system.bodies[i].mass , 6) / (2 * @sim_radius)) * @sim_radius)
            #width = ((Math.log(@current_solar_system.bodies[i].mass , 6) / (2 * @sim_radius)) * 6000)
            width = (1000000 / (@sim_radius*1000000)) * 6000 
            is_in_frame , width_x = in_frame?(pos, width)
            if is_in_frame
                Gosu.draw_rect(pos.x,pos.y,width_x,width, Gosu::Color::RED)
            end
            i += 1
        end
    end

    def in_frame?(coords,width)
        in_frame = false
        if ((coords.x  + (width / 2)> 4000 && coords.x - (width/2) < 16000)&&(coords.y + (width / 2) > 0 &&coords.y  - (width / 2) < 12000))
            temp_x = coords.x - width / 2
            coords.y -= width / 2 
            if (coords.x - width / 2 < 4000)
                #puts coords.x
                #puts width / 2
                #puts 4000 - (coords.x - (width / 2))
                width -= 4000 - (coords.x - (width / 2))
                coords.x = 4000
           
            else    
                coords.x = temp_x
            end 
            in_frame = true
        end
        return in_frame , width
    end

    def make_coords_gosu(coords)
        diff_x = coords.x - @sim_centre.x
        diff_y = coords.y - @sim_centre.y
        dslx = diff_x/@sim_radius
        dsly = diff_y/@sim_radius
        pos_x = 6000 + (6000*dslx) + UIX
        pos_y = 6000 + (6000*dsly)
        return Vector2D.new(pos_x,pos_y)
    end
    def do_gravity
        # Reset all accelerations
        @current_solar_system.bodies.each do |body|
            body.acceleration = Vector2D.new(0, 0)
        end

        # Calculate net forces (Newton's 3rd law)
        bodies = @current_solar_system.bodies
        for i in 0...bodies.size
            for j in (i+1)...bodies.size
            apply_gravitational_force(bodies[i], bodies[j])
            end
        end
        end

    def apply_gravitational_force(b1, b2)
        dx = (b2.position.x - b1.position.x)
        dy = (b2.position.y - b1.position.y)
        r_squared = dx * dx + dy * dy
        r = Math.sqrt(r_squared)
        force = GRAVCONST * b1.mass * b2.mass / r_squared

        # Normalize direction
        ax = force * dx / r / b1.mass
        ay = force * dy / r / b1.mass
        bx = -force * dx / r / b2.mass
        by = -force * dy / r / b2.mass

        b1.acceleration.x += ax
        b1.acceleration.y += ay
        b2.acceleration.x += bx
        b2.acceleration.y += by 
    end

    def update_all_positions
        dt = @current_solar_system.time_scale

        # Half-step velocity update
        @current_solar_system.bodies.each do |body|
            body.velocity.x += 0.5 * body.acceleration.x * dt
            body.velocity.y += 0.5 * body.acceleration.y * dt
        end

        # Full-step position update
        @current_solar_system.bodies.each do |body|
            body.position.x += body.velocity.x * dt 
            body.position.y += body.velocity.y * dt 
            #puts Math.sqrt(body.position.x*body.position.x + body.position.y*body.position.y)
            body.coords.x = body.position.x / 1e9
            body.coords.y = body.position.y / 1e9
        end

        # Recalculate accelerations based on new positions
        do_gravity

        # Final half-step velocity update
        @current_solar_system.bodies.each do |body|
            body.velocity.x += 0.5 * body.acceleration.x * dt
            body.velocity.y += 0.5 * body.acceleration.y * dt
        end
    end


    # def do_gravity()
    #     i = 0
    #     while i < @current_solar_system.bodies.count
    #         j = i + 1
    #         while j < @current_solar_system.bodies.count
    #             calculate_gravity(@current_solar_system.bodies[i],@current_solar_system.bodies[j])
    #             j += 1
    #         end
    #         i += 1
    #     end
    # end

    # def calculate_gravity(body1, body2)
    #     x_dif = (body1.position.x * 1000000000) - (body2.position.x * 1000000000.0)
    #     y_dif = (body1.position.y * 1000000000) - (body2.position.y * 1000000000.0)
    #     radius = ((x_dif ** 2) + (y_dif ** 2)) ** (0.5)
    #     puts "radius: " + (radius/100000).to_s
    #     puts (radius ** 2.0).to_s
    #     force = (GRAVCONST * body1.mass * body2.mass) / (radius ** 2.0)
    #     #puts force.to_s
    #     dir_x = sign(x_dif)
    #     dir_y = sign(y_dif)
    #     angle = Math.atan((y_dif / x_dif).abs)
    #     acceleration1 = force/body1.mass
    #     acceleration2 = force/body2.mass
    #     racceleration1 = Vector2D.new(((acceleration1 * Math.cos(angle) * dir_x)/1000000.0), ((acceleration1 * Math.sin(angle) * dir_y)/1000000.0))
    #     #puts racceleration1.x
    #     racceleration2 = Vector2D.new(((acceleration2 * Math.cos(angle) * dir_x)/1000000.0), ((acceleration2 * Math.sin(angle) * dir_y)/1000000.0))
    #     body1.velocity.add_vector(racceleration1)
    #     body2.velocity.add_vector(racceleration2)
    # end

    # def update_all_positions
    #     i = 0
    #     while i < @current_solar_system.bodies.count
    #         @current_solar_system.bodies[i].position.x += @current_solar_system.bodies[i].velocity.x
    #         #puts @current_solar_system.bodies[i].name
    #         #puts @current_solar_system.bodies[i].position.x
    #         @current_solar_system.bodies[i].position.y += @current_solar_system.bodies[i].velocity.y
    #         i += 1
    #     end
    # end

    


end


SolarSystemSim.new.show()













#credit https://stackoverflow.com/questions/20538670/how-to-extract-the-sign-of-an-integer-in-ruby






