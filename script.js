const p_radii = [22,33,50,70,112,138,165,190]
let p_radians = new Array(8).fill(0)
const p_velocities = [1.607, 1.174,1,0.802, 0.434, 0.323, 0.228, 0.182]
let x =0;
/*setInterval( ()=>
    {
        const planets = document.querySelectorAll('.object')

    planets.forEach( (planet,index)=>
        {
            planet.style.left= `${x}vmin`
            x+=10
        })
    },1000)*/
class Solar_System_entity 
{
    constructor(mass,position,velocity,element,system)
    {
        
        this.mass=mass;
        this.position =position;
        this.velocity= velocity;
        this.element=element;
        system.AddBody(this);
        this.sizeMass();
        element.style.left =`${position[0]}px`
        element.style.top =`${position[1]}px`

    }
    Move()
    {
        this.position[0]=this.element.style.left;
        this.position[1]=this.element.style.top;
        this.position[0]=this.position[0].substring(0,this.position[0].length-2)
        this.position[1]=this.position[1].substring(0,this.position[1].length-2)
        this.element.style.left=`${ Number(this.position[0])+Number(this.velocity[0])}px`
        this.element.style.top=`${Number(this.position[1])+Number(this.velocity[1])}px`
        console.log(this.velocity)
    }
    sizeMass()
    {
        let logThing= Math.log2(this.mass)
        let minScale=12;
        if (logThing>= minScale)
            {
                this.element.style.width=`${logThing}px`
                this.element.style.height=`${logThing}px`
            }
            else
            {
                this.element.style.width=`${12}px`
                this.element.style.height=`${12}px`
            }
    }
}
    class Solar_System
{
    constructor()
    {
        this.bodies=[];
    }
    AddBody(fish)
    {
        this.bodies.push(fish)
    }
    RemoveBody(fish)
    {
        if (this.bodies.includes(fish))
            {
                this.bodies.splice(this.bodies.findIndex(fish))
            }
    }
    UpdateAll()
    {
        this.DoGravity();
        this.bodies.forEach((body) =>{body.Move();})
    }
    DoGravity()
    {
        const gravConst= 0.0000000000667408;
        var check=this.bodies.length-1
        this.bodies.forEach((body,index,array)=>
            {
                let bodyx=body.element.style.left;
                let bodyy=body.element.style.top;
                bodyx=bodyx.substring(0,bodyx.length-2)
                bodyy=bodyy.substring(0,bodyy.length-2)

               // console.log(bodyx)
                for (let i=index;i<check;i++)
                    {
                        let bodiesx=this.bodies[i+1].element.style.left;
                        let bodiesy=this.bodies[i+1].element.style.top;
                        bodiesx=bodiesx.substring(0,bodiesx.length-2)
                        bodiesy=bodiesy.substring(0,bodiesy.length-2)
                        var radius = Math.sqrt(Math.pow(bodiesx-bodyx,2)+Math.pow(bodiesy-bodyy,2));
                       // console.log(bodiesx);
                        //console.log(bodiesx+body.element.style.left);

                        var force = (body.mass*this.bodies[i+1].mass)/Math.pow(radius,2)
                        let dirX=Math.sign(bodiesx-bodyx)*1;
                        let dirY=Math.sign(bodiesy-bodyy)*1;                       
                        var radian=Math.atan(Math.abs(bodyy-bodiesy)/Math.abs(bodyx-bodiesx))
                        var acc=force/body.mass;
                        const acceleration= [];
                        acceleration[0]=acc*Math.cos(radian)*dirX;
                        acceleration[1]=acc*Math.sin(radian)*dirY;
                        body.velocity[0]+=acceleration[0];
                        body.velocity[1]+=acceleration[1];
                        acc=force/this.bodies[i+1].mass;
                        const accelerationo= [];
                        accelerationo[0]=acc*Math.cos(90-radian)*-dirX;
                        accelerationo[1]=acc*Math.sin(90-radian)*-dirY;
                        this.bodies[i+1].velocity[0]+=accelerationo[0];
                        this.bodies[i+1].velocity[1]+=accelerationo[1];
                    }
                    check--;
            })
    }


}
class Planet extends Solar_System_entity
{

}
class Sun extends Solar_System_entity
{

}
Solar = new Solar_System();
const planets = document.querySelectorAll('.planet');
const thingo = document.getElementById("Earth");
Earth = new Planet(1,[600,500],[0,4],document.getElementById("Earth"),Solar);
Sun_the = new Sun(10000 ,[1000,500],[0,0],document.getElementById("Sun"),Solar);
//Sun_2 = new Sun(10000,[1500,500],[0,0],document.getElementById("Sun2"),Solar);
setInterval( ()=>
    {
        Solar.UpdateAll();
    },1);