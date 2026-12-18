from sqlalchemy.orm import Session

from . import models, schemas



def create_employee(
    db: Session,
    employee: schemas.EmployeeCreate
):

    db_employee = models.Employee(
        name=employee.name,
        department=employee.department
    )


    db.add(db_employee)

    db.commit()

    db.refresh(db_employee)


    return db_employee




def get_employees(db: Session):

    return db.query(
        models.Employee
    ).all()



def get_employee(
    db: Session,
    employee_id: int
):

    return db.query(
        models.Employee
    ).filter(
        models.Employee.id == employee_id
    ).first()



def delete_employee(
    db: Session,
    employee_id: int
):

    employee = get_employee(
        db,
        employee_id
    )


    if employee:

        db.delete(employee)

        db.commit()


    return employee

