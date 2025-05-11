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
    attr_accessor :mass, :position, :velocity, :name
    def initialize(mass, position, velocity, name)
        @mass = mass
        @position = position
        @velocity = velocity
        @name  = name
    end
end

class SolarSystem
    attr_accessor :bodies, :radius
    def initialize(gravel)
        @bodies = Array.new()
        @radius = gravel
    end

end

def create_solar_system()
    sun = CelestialBody.new(1989000000000000000000000000000, Vector2D.new(0,0), Vector2D.new(0,0), "Sun")
    earth = CelestialBody.new(5960000000000000000000000, Vector2D.new(-149.0,0), Vector2D.new(0,0.3),"Earth")
    gravel = CelestialBody.new(5960000000000000000000000, Vector2D.new(149.0,0), Vector2D.new(0,-0.3 ),"????")
    earth2 = CelestialBody.new(5960000000000000000000000, Vector2D.new(0,-149.0), Vector2D.new(0.3,0),"Earth2")
    earth3 = CelestialBody.new(5960000000000000000000000, Vector2D.new(0,149.0), Vector2D.new(-0.3,0),"Earth3")
    earth4 = CelestialBody.new(5960000000000000000000000, Vector2D.new(105.358910397,105.358910397), Vector2D.new(0.212132034356,-0.212132034356),"Earth4")
    earth5 = CelestialBody.new(5960000000000000000000000, Vector2D.new(105.358910397,-105.358910397), Vector2D.new(-0.212132034356,-0.212132034356),"Earth5")
    earth6 = CelestialBody.new(5960000000000000000000000, Vector2D.new(-105.358910397,105.358910397), Vector2D.new(0.212132034356,0.212132034356),"Earth6")
    earth7 = CelestialBody.new(5960000000000000000000000, Vector2D.new(-105.358910397,-105.358910397), Vector2D.new(-0.212132034356,0.212132034356),"Earth7")

    
    system = SolarSystem.new(6000)
    system.bodies << sun
    system.bodies << earth
    system.bodies << gravel
    system.bodies << earth3
    system.bodies << earth2
    system.bodies << earth4
    system.bodies << earth5
    system.bodies << earth6
    system.bodies << earth7



    return system
end

#credit
def sign(num)
    [0,1,-1][num<=>0]
end

class SolarSystemSim < Gosu::Window
    def initialize()
        super(16000,12000, false , 10)
        @sim_radius = 187.5
        @sim_centre = Vector2D.new(0,0)
        @current_solar_system = create_solar_system()
        @is_paused = false
        @is_playing = false
    end

    def button_down(id)
        puts id
        case id
            #plus(zoom in)
        when 46
            @sim_radius = @sim_radius / 2
            puts @sim_radius
            
            #minus(zoom out)
        when 45
            @sim_radius = @sim_radius * 2
            puts @sim_radius
        
        when 80||4
            @sim_centre.x -=50
            puts @sim_centre
        
        when 79||7
            @sim_centre.x +=50
            puts @sim_centre

        when 81||22
            @sim_centre.y +=50
            puts @sim_centre

        when 82||26
            @sim_centre.y -=50
            puts @sim_centre
        
        when 44
            @is_paused = !@is_paused
        end


    end

    def update()
        #puts @current_solar_system.bodies[0].position.x
        unless @is_paused
            do_gravity
            update_all_positions
        else
            unless @is_playing
                system("start", "",'C:\Users\akira\OneDrive\Desktop\Youtube\Audio\Songs\chill\Where to Walk - Aaron Lieberman.mp3')
                @is_playing=true
            end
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
            pos = make_coords_gosu(@current_solar_system.bodies[i].position)
            #puts ((Math.log(@current_solar_system.bodies[i].mass , 6) / (2 * @sim_radius)) * @sim_radius)
            #width = ((Math.log(@current_solar_system.bodies[i].mass , 6) / (2 * @sim_radius)) * 6000)
            width = (1000000 / (@sim_radius*1000000)) * 6000
            Gosu.draw_rect(pos.x - width/2,pos.y-width/2,width,width, Gosu::Color::RED)
            i += 1
        end
    end

    def in_frame?(body,sim_radius,sim_centre)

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

    def do_gravity()
        i = 0
        while i < @current_solar_system.bodies.count
            j = i + 1
            while j < @current_solar_system.bodies.count
                calculate_gravity(@current_solar_system.bodies[i],@current_solar_system.bodies[j])
                j += 1
            end
            i += 1
        end
    end

    def calculate_gravity(body1, body2)
        x_dif = (body1.position.x * 1000000) - (body2.position.x * 1000000)
        y_dif = (body1.position.y * 100000)- (body2.position.y * 1000000)
        radius = ((x_dif ** 2) + (y_dif ** 2)) ** (0.5)
        #puts "radius: " + (radius/1000000).to_s
        force = (GRAVCONST * body1.mass * body2.mass) / (radius ** 2)
        #puts force.to_s
        dir_x = sign(x_dif)
        dir_y = sign(y_dif)
        angle = Math.atan((y_dif / x_dif).abs)
        acceleration1 = force/body1.mass
        acceleration2 = force/body2.mass
        racceleration1 = Vector2D.new((acceleration1 * Math.cos(angle) * dir_x)/1000000, (acceleration1 * Math.sin(angle) * dir_y)/1000000)
        #puts racceleration1.x
        racceleration2 = Vector2D.new((acceleration2 * Math.cos(angle) * dir_x)/1000000, (acceleration2 * Math.sin(angle) * dir_y)/1000000)
        body1.velocity.add_vector(racceleration1)
        body2.velocity.add_vector(racceleration2)
    end

    def update_all_positions
        i = 0
        while i < @current_solar_system.bodies.count
            @current_solar_system.bodies[i].position.x += @current_solar_system.bodies[i].velocity.x
            #puts @current_solar_system.bodies[i].name
            #puts @current_solar_system.bodies[i].position.x
            @current_solar_system.bodies[i].position.y += @current_solar_system.bodies[i].velocity.y
            i += 1
        end
    end

    


end


SolarSystemSim.new.show()













#credit https://stackoverflow.com/questions/20538670/how-to-extract-the-sign-of-an-integer-in-ruby






