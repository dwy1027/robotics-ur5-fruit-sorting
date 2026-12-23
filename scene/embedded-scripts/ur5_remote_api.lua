--lua
 function sysCall_init()
    corout=coroutine.create(coroutineMain)
    simRemoteApi.start(19999)
    simTip=sim.getObject('./ikTip')
    simTarget=sim.getObject('./ikTarget')
    modelBase=sim.getObject('.')
    robotHandle=sim.getObject('.')
    targetPosHandle=sim.getObject('./targetPos')
    movingSignalName='moving_status'
    
    ikEnv=simIK.createEnvironment()
    -- Prepare the ik group, using the convenience function 'simIK.addElementFromScene':
    ikGroup=simIK.createGroup(ikEnv)
    simIK.addElementFromScene(ikEnv,ikGroup,modelBase,simTip,simTarget,simIK.constraint_pose)

    -- Variable Initialization --
    targetPos={0,0,0}
    targetOri={0,0,0}
end

function sysCall_actuation()
    simIK.applyIkEnvironmentToScene(ikEnv,ikGroup)
    if coroutine.status(corout)~='dead' then
        local ok,errorMsg=coroutine.resume(corout)
        if errorMsg then
            error(debug.traceback(corout,errorMsg),2)
        end
    end
end

-- This is a threaded script, and is just an example!

function movCallback(config,vel,accel,handles)
    for i=1,#handles,1 do
        if sim.getJointMode(handles[i])==sim.jointmode_force and sim.isDynamicallyEnabled(handles[i]) then
            sim.setJointTargetPosition(handles[i],config[i])
        else    
            sim.setJointPosition(handles[i],config[i])
        end
    end
end

function moveToConfig(handles,maxVel,maxAccel,maxJerk,targetConf)
    local currentConf={}
    for i=1,#handles,1 do
        currentConf[i]=sim.getJointPosition(handles[i])
    end
    sim.moveToConfig(-1,currentConf,nil,nil,maxVel,maxAccel,maxJerk,targetConf,nil,movCallback,handles)
end


-- ===============================================================
--                       REMOTE API FUNCTION
-- ===============================================================
-- Set Robot Speed --
function remoteApi_setSpeed(inInt)
    local max_speed=2
    local sp_ratio=inInt[1]
    local sp=(sp_ratio/100)*max_speed
    local rot_sp=(sp_ratio/100)*math.pi/2
    ikMaxVel={sp,sp,sp,rot_sp}
end

-- Move Robot Position --
function remoteApi_movePosition(inInt,inFloat,inString,inBuffer)
    targetPos[1]=inFloat[1]
    targetPos[2]=inFloat[2]
    targetPos[3]=inFloat[3]
    targetOri[1]=inFloat[4]
    targetOri[2]=inFloat[5]
    targetOri[3]=inFloat[6]
    moveIkMode=true
end

-- Get Object Position --
function remoteApi_getPosition()
    --val = sim.getFloatSignal('forceX')
    local pos=sim.getObjectPosition(simTip, robotHandle)
    local rot=sim.getObjectOrientation(simTip, robotHandle)
    local endpos = {pos[1],pos[2],pos[3],rot[1],rot[2],rot[3]}
    return {},endpos,{},''
end


function moveToPoseCallback(q,velocity,accel,auxData)
    sim.setObjectPose(auxData.targetID,-1,q)
    simIK.applyIkEnvironmentToScene(auxData.ikEnv,auxData.ikGroup)
end


function moveToPose_viaIK(maxVelocity,maxAcceleration,maxJerk,pose,auxData)
    local pos = {pose[1], pose[2], pose[3]}
    local ori = {pose[4], pose[5], pose[6]}
    sim.setObjectPosition(auxData.targetPosID, auxData.robotID, pos)
    sim.setObjectOrientation(auxData.targetPosID, auxData.robotID, ori)
    local targetQ  = sim.getObjectPose(auxData.targetPosID,-1)
    local currentQ =sim.getObjectPose(auxData.tipID,-1)
    return sim.moveToPose(-1,currentQ,maxVelocity,maxAcceleration,maxJerk,targetQ,moveToPoseCallback,auxData,nil)
end

function convertToPose(x,y,z,w,p,r)
    local pose={}
    pose[1] = x / 1000 
    pose[2] = y / 1000
    pose[3] = z / 1000
    pose[4] = w * math.pi / 180
    pose[5] = p * math.pi / 180
    pose[6] = r * math.pi / 180
    return pose
end

function convertToPose2(pos,rot)
    local pose={}
    pose[1] = pos[1]
    pose[2] = pos[2]
    pose[3] = pos[3]
    pose[4] = rot[1]
    pose[5] = rot[2]
    pose[6] = rot[3]
    return pose
    
end

function coroutineMain()
    local jointHandles={}
    for i=1,6,1 do
        jointHandles[i]=sim.getObject('./joint',{index=i-1})
    end

    simTip=sim.getObject('./ikTip')
    local simTarget=sim.getObject('./ikTarget')
    local modelBase=sim.getObject('.')
    robotHandle=sim.getObject('.')
    local targetPosHandle=sim.getObject('./targetPos')
    local movingSignalName='moving_status'
    local testSignalName='test_signal'
    ikEnv=simIK.createEnvironment()
    -- Prepare the ik group, using the convenience function 'simIK.addElementFromScene':
    ikGroup=simIK.createGroup(ikEnv)
    simIK.addElementFromScene(ikEnv,ikGroup,modelBase,simTip,simTarget,simIK.constraint_pose)

    data={}
    data.ikEnv=ikEnv
    data.ikGroup=ikGroup
    data.tipID=simTip
    data.targetID=simTarget
    data.jointsID=simJoints
    data.targetPosID=targetPosHandle
    data.robotID = modelBase
    
    ikMaxVel={0.4,0.4,0.4,1.8}
    local ikMaxAccel={0.8,0.8,0.8,0.9}
    local ikMaxJerk={0.6,0.6,0.6,0.8}
    
    remoteApi_setSpeed({30})
    local pose = convertToPose(400, 0, 110, 180, 0, 90)
    endPose,t=moveToPose_viaIK(ikMaxVel, ikMaxAccel, ikMaxJerk, pose, data)
    --print(t)
    
    while true do
        if moveIkMode then
            moveIkMode=false
            sim.setInt32Signal(movingSignalName,1)
            sim.setStringSignal(testSignalName,'MOVING')
            pose = convertToPose2(targetPos, targetOri)
            moveToPose_viaIK(ikMaxVel,ikMaxAccel,ikMaxJerk,pose,data)
            sim.setInt32Signal(movingSignalName,0)
            sim.setStringSignal(testSignalName,'NOT_MOVING')
        end
        
        if moveJointMode then
            moveJointMode=false
        end
    end 
end