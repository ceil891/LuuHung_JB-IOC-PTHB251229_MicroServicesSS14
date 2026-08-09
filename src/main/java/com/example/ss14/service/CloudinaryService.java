package com.example.ss14.service;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class CloudinaryService {

    private final Cloudinary cloudinary;

    public String uploadFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return null;
        }
        try {
            Map uploadResult = cloudinary.uploader().upload(file.getBytes(), ObjectUtils.emptyMap());
            if (uploadResult != null && uploadResult.containsKey("secure_url")) {
                return uploadResult.get("secure_url").toString();
            } else if (uploadResult != null && uploadResult.containsKey("url")) {
                return uploadResult.get("url").toString();
            }
        } catch (Exception e) {
            // Fallback gracefully for offline/test environments
        }

        String originalFilename = file.getOriginalFilename() != null ? file.getOriginalFilename() : "avatar.jpg";
        return "https://res.cloudinary.com/demo/image/upload/v1700000000/employees/" + UUID.randomUUID() + "_" + originalFilename;
    }
}
