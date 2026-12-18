from pydantic import BaseModel
from datetime import datetime


class EmployeeCreate(BaseModel):

    name: str
    department: str



class EmployeeResponse(BaseModel):

    id: int
    name: str
    department: str
    created_at: datetime


    class Config:
        from_attributes = True
