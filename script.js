const canvas=document.getElementById("myCanvas")
const ctx = canvas.getContext("2d");
ctx.fillStyle = "white";
var ms_to_md=86400;
var m_to_px=1000000000;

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
    constructor(mass,position,velocity,element,system,n)
    {
        
        this.mass=mass;
        this.position =position;
        this.velocity=[];
        this.velocity[0]= velocity[0];
        this.velocity[1]= velocity[1];
        this.element=element;
        system.AddBody(this);
        this.sizeMass();
        element.style.left =`${position[0]}px`
        element.style.top =`${position[1]}px`
        this.n=n;
        this.hasOrbited=false;
        let temp= velocity[1]/ms_to_md
        this.timeThingy= (2*Math.PI*(4500-position[0])*m_to_px)/(temp)
        this.timeThingy=this.timeThingy/60**2
        this.timeCounter=0;

    }
    /**Code to move the planets, run every millisecond */
    Move()
    {
        //resets the location information of the element
        this.position[0]=this.element.style.left;
        this.position[1]=this.element.style.top;
        //removes px from the information
        this.position[0]=this.position[0].substring(0,this.position[0].length-2)
        this.position[1]=this.position[1].substring(0,this.position[1].length-2)

        ctx.fillRect(this.position[0],this.position[1],1,1)
        /*if(!this.hasOrbited&&this.n!="Sun")
        {
            const para = document.createElement("span");
            para.style.position="absolute"
            para.style.borderRadius=`${50}%`
            para.style.height=`${1}px`
            para.style.width=`${1}px`

            let bodiesx=this.element.style.width;
            let bodiesy=this.element.style.height;
            bodiesx=Number(bodiesx.substring(0,bodiesx.length-2))
            bodiesy=Number(bodiesy.substring(0,bodiesy.length-2))
            let bodiesx1=this.element.style.left;
            let bodiesy1=this.element.style.top;
            bodiesx1=Number(bodiesx1.substring(0,bodiesx1.length-2))
            bodiesy1=Number(bodiesy1.substring(0,bodiesy1.length-2))

            para.style.left=`${bodiesx1+(bodiesx/2)}px`
            para.style.top=`${bodiesy1+(bodiesy/2)}px`
            para.style.backgroundColor="white"

            document.body.appendChild(para)
        }*/
        //sets velocity information, converting from m/y to px/y
        this.element.style.left=`${ Number(this.position[0])+Number(this.velocity[0])/m_to_px}px`
        this.element.style.top=`${Number(this.position[1])+Number(this.velocity[1])/m_to_px}px`
        this.timeCounter+=24;
        //console.log(this.velocity + " "+ this.element)
        if (this.timeCounter>this.timeThingy)
            {
                this.hasOrbited=true;
            }
    }

    //sizes the planets logarithmically based on mass
    sizeMass()
    {
        let logThing= Math.log10(this.mass)
        let minScale=12;
        //checks to see if planet meets minimum size reqs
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
    //gravity function that runs every millisecond. Loops through every pair of solar entities
    DoGravity()
    {
        const gravConst= 0.0000000000667408;
        //Maximum of internal for loop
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
                        var radius = Math.sqrt(Math.pow(bodiesx-bodyx,2)+Math.pow(bodiesy-bodyy,2))*m_to_px;
                        //console.log(bodiesx);
                        //console.log(bodiesx+body.element.style.left);

                        var force = (gravConst*body.mass*this.bodies[i+1].mass)/Math.pow(radius,2)
                        var dirX=Math.sign(bodiesx-bodyx)*1;
                        var dirY=Math.sign(bodiesy-bodyy)*1;
                        if (dirX==0)
                            {dirX=1}
                        if (dirY==0)
                            {dirY=1}
                        var radian=Math.atan(Math.abs(bodyy-bodiesy)/Math.abs(bodyx-bodiesx))
                        var acc=force/body.mass;
                        let acceleration= [];
                        acceleration[0]=acc*Math.cos(radian)*dirX*ms_to_md**2;
                        acceleration[1]=acc*Math.sin(radian)*dirY*ms_to_md**2;
                        body.velocity[0]+=acceleration[0];
                        body.velocity[1]+=acceleration[1];
                        acc=force/this.bodies[i+1].mass;
                        let accelerationo= [];
                        accelerationo[0]=acc*Math.cos(90-radian)*-dirX*ms_to_md**2;
                        accelerationo[1]=acc*Math.sin(90-radian)*-dirY*ms_to_md**2;
                        this.bodies[i+1].velocity[0]+=accelerationo[0];
                        this.bodies[i+1].velocity[1]+=accelerationo[1];
                        if(body.n=="Earth")
                            {
                                
                                let vel=Math.sqrt(body.velocity[0]**2+body.velocity[1]**2)
                                vel=vel/ms_to_md
                                
                                document.getElementById("ES").innerText="speed: " + vel +"m/s";
                                document.getElementById("rad").innerText="radius: " + radius/1000000000 +"px";

                            }
                    }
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
Earth = new Planet(5960000000000000000000000,[4351.3,4500],[0,30000*ms_to_md],document.getElementById("Earth"),Solar,"Earth");
Mercury = new Planet(330100000000000000000000,[4442,4500],[0,47870*ms_to_md],document.getElementById("Mercury"),Solar,"Mercury");
Mars = new Planet(641700000000000000000000,[4273,4500],[0,24000*ms_to_md],document.getElementById("Mars"),Solar,"Mars");
Venus = new Planet(4867000000000000000000000,[4391,4500],[0,35000*ms_to_md],document.getElementById("Venus"),Solar,"Venus");
Jupiter = new Planet(1898000000000000000000000000,[3800.1,4500],[0,13007*ms_to_md],document.getElementById("Jupiter"),Solar,"Jupiter");
Saturn = new Planet(568300000000000000000000000,[3100,4500],[0,9690*ms_to_md],document.getElementById("Saturn"),Solar,"Saturn");
Uranus = new Planet(86810000000000000000000000,[1600,4500],[0,6810*ms_to_md],document.getElementById("Uranus"),Solar,"Uranus");
Neptune = new Planet(102400000000000000000000000,[0,4500],[0,5430*ms_to_md],document.getElementById("Neptune"),Solar,"Neptune");
Sun_the = new Sun(1989000000000000000000000000000 ,[4500,4500],[0,0],document.getElementById("Sun"),Solar,"Sun");
//Moon = new Planet(73480000000000000000000,[])
//Sun_2 = new Sun(19890000000000000000000000000000,[5500,5000],[0,3000000000],document.getElementById("Sun2"),Solar,"Sun 2");
setInterval( ()=>
    {
        Solar.UpdateAll();
    },1);

function click()
{
    document.addEventListener('click',function(event)
{
    var target = event.target
    ctx.fillRect(event.pageX,event.pageY,2,2)
})
}
click()