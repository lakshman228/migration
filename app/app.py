from fastapi import FastAPI, Depends, HTTPException

from sqlalchemy.orm import Session
from .database import get_db

from . import models, schemas, crud



# Create tables




app = FastAPI(
    title="Employee Deployment Demo",
    version="1.0.0"
)




@app.get("/")
def home():

    return {
        "message": "Employee API Running"
    }




@app.get("/health")
def health():

    return {
        "status": "UP"
    }




@app.post(
    "/employees",
    response_model=schemas.EmployeeResponse
)
def create_employee(
    employee: schemas.EmployeeCreate,
    db: Session = Depends(get_db)
):

    return crud.create_employee(
        db,
        employee
    )




@app.get(
    "/employees",
    response_model=list[schemas.EmployeeResponse]
)
def list_employees(
    db: Session = Depends(get_db)
):

    return crud.get_employees(
        db
    )




@app.get(
    "/employees/{employee_id}",
    response_model=schemas.EmployeeResponse
)
def get_employee(
    employee_id: int,
    db: Session = Depends(get_db)
):

    employee = crud.get_employee(
        db,
        employee_id
    )


    if not employee:

        raise HTTPException(
            status_code=404,
            detail="Employee not found"
        )


    return employee




@app.delete(
    "/employees/{employee_id}"
)
def delete_employee(
    employee_id: int,
    db: Session = Depends(get_db)
):

    employee = crud.delete_employee(
        db,
        employee_id
    )


    if not employee:

        raise HTTPException(
            status_code=404,
            detail="Employee not found"
        )


    return {
        "message": "Employee deleted"
    }
