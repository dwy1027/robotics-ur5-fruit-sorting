--lua
function sysCall_init() 
    ui=simGetUIHandle('ROBOTIQ_85_UI')
    j1=sim.getObjectHandle('ROBOTIQ_85_active1')
    j2=sim.getObjectHandle('ROBOTIQ_85_active2')
    effector = 0 --activte/deactivate end effector
end
-- See the end of the script for instructions on how to do efficient grasping


function sysCall_cleanup() 
 
end 

function gripper(inInts,inFloats,inStrings,inBuffer)
    effector=inInts[1]
    return {},{},{},''
end

function sysCall_actuation() 
    --closing=sim.boolAnd32(simGetUIButtonProperty(ui,3),sim.buttonproperty_isdown)~=0
    if (effector==1) then
        closing = true
    else
        closing = false
    end
    
    p1=sim.getJointPosition(j1)
    p2=sim.getJointPosition(j2)
    
    if (closing) then
    
    
    -- a) In the initialization phase, retrieve some handles:
    -- 
        connector=sim.getObjectHandle('ROBOTIQ_85_attachPoint')
        objectSensor=sim.getObjectHandle('ROBOTIQ_85_attachProxSensor')
    
    -- b) Before closing the gripper, check which dynamically non-static and respondable object is
    --    in-between the fingers. Then attach the object to the gripper:
    --
        index=0
        while true do
            shape=sim.getObjects(index,sim.object_shape_type)
            if (shape==-1) then
                break
            end
            if (sim.getObjectInt32Parameter(shape,sim.shapeintparam_static)==0) and (sim.getObjectInt32Parameter(shape,sim.shapeintparam_respondable)~=0) and (sim.checkProximitySensor(objectSensor,shape)==1) then
             -- Ok, we found a non-static respondable shape that was detected
                attachedShape=shape
             -- Do the connection:
                sim.setObjectParent(attachedShape,connector,true)
                break
            end
            index=index+1
        end
    
    
    
    
        if (p1<p2-0.008) then
            sim.setJointTargetVelocity(j1,-0.01)
            sim.setJointTargetVelocity(j2,-0.04)
        else
            sim.setJointTargetVelocity(j1,-0.04)
            sim.setJointTargetVelocity(j2,-0.04)
        end
        

        
    else
        if (p1<p2) then
            sim.setJointTargetVelocity(j1,0.04)
            sim.setJointTargetVelocity(j2,0.02)
        else
            sim.setJointTargetVelocity(j1,0.02)
            sim.setJointTargetVelocity(j2,0.04)
        end
   end
  
end 
