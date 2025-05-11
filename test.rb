def main
    #puts ARGV[0].to_s
    #puts sign(ARGV[0].to_i).to_s
    make_coords_gosu(Vector2D.new(-400.0,0))
    puts Math.log(5972000000000000000000000,1.5).to_s
end
UIX = 4000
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
def sign(num)
    [1,1,-1][num<=>0]
end

def make_coords_gosu(coords)
    sim_centre = Vector2D.new(0,0)
    sim_radius = 6000.0
    diff_x = coords.x - sim_centre.x
    diff_y = coords.y - sim_centre.y
    dslx = diff_x/sim_radius
    dsly = diff_y/sim_radius
    pos_x = 6000 + (6000*dslx) + UIX
    pos_y = 6000 + (6000*dsly)
    return Vector2D.new(pos_x,pos_y)
end
main