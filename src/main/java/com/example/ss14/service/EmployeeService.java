package com.example.ss14.service;

import com.example.ss14.dto.EmployeeCreateDTO;
import com.example.ss14.dto.EmployeeResponseDTO;
import com.example.ss14.entity.Employee;
import com.example.ss14.repository.EmployeeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class EmployeeService {

    private final EmployeeRepository employeeRepository;
    private final CloudinaryService cloudinaryService;

    public EmployeeResponseDTO createEmployee(EmployeeCreateDTO dto) {
        String avatarUrl = null;
        if (dto.getAvatarFile() != null && !dto.getAvatarFile().isEmpty()) {
            avatarUrl = cloudinaryService.uploadFile(dto.getAvatarFile());
        }

        Employee employee = Employee.builder()
                .fullName(dto.getFullName())
                .email(dto.getEmail())
                .department(dto.getDepartment())
                .avatarUrl(avatarUrl)
                .build();

        Employee savedEmployee = employeeRepository.save(employee);

        return mapToResponse(savedEmployee);
    }

    public List<EmployeeResponseDTO> getAllEmployees() {
        return employeeRepository.findAll().stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    private EmployeeResponseDTO mapToResponse(Employee employee) {
        return EmployeeResponseDTO.builder()
                .id(employee.getId())
                .fullName(employee.getFullName())
                .email(employee.getEmail())
                .department(employee.getDepartment())
                .avatarUrl(employee.getAvatarUrl())
                .build();
    }
}
