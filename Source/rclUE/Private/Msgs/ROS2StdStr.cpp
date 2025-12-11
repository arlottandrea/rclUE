// Copyright 2021-2024 Rapyuta Robotics Co., Ltd.
// Manual addition for std_msgs/msg/String

#include "Msgs/ROS2StdStr.h"

#include "Kismet/GameplayStatics.h"

void UROS2StdStrMsg::Init()
{
    std_msgs__msg__String__init(&string_msg);
}

void UROS2StdStrMsg::Fini()
{
    std_msgs__msg__String__fini(&string_msg);
}

const rosidl_message_type_support_t* UROS2StdStrMsg::GetTypeSupport() const
{
    return ROSIDL_GET_MSG_TYPE_SUPPORT(std_msgs, msg, String);
}

void UROS2StdStrMsg::SetMsg(const FROSStdStr& Inputs)
{
    Inputs.SetROS2(string_msg);
}

void UROS2StdStrMsg::GetMsg(FROSStdStr& Outputs) const
{
    Outputs.SetFromROS2(string_msg);
}

void* UROS2StdStrMsg::Get()
{
    return &string_msg;
}

FString UROS2StdStrMsg::MsgToString() const
{
    /* TODO: Fill here */
    checkNoEntry();
    return FString();
}
