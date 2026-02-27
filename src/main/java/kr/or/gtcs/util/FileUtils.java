package kr.or.gtcs.util;

import java.io.File;
import java.io.IOException;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import kr.or.gtcs.dto.AttachentsDTO;
import lombok.RequiredArgsConstructor;

@Component
@RequiredArgsConstructor
public class FileUtils {
	
	@Value("${file.upload-path}")
	private String uploadPath;
	
	/**
	 * @param refid 신고번호 게시글번호(식별자)
	 * @param refType 참조 유형. IMPORT, EXPORT, BOARD.
	 * @param fileType 파일 종류. INVOICE, BL, PACKING.
	 * @param file 실제파일
	 * @param subDir 저장될 경로
	 * @return 파일저장 dto
	 */
	public AttachentsDTO uploadFile(String refid, String refType, String fileType, MultipartFile file) {
		if (file == null || file.isEmpty()) return null;
		
		File dir = new File(uploadPath, refType+"/"+fileType);
        if (!dir.exists()) dir.mkdirs();
		
        String originalName = file.getOriginalFilename();
//        String extension = originalName.substring(originalName.lastIndexOf("."));
        
        String saveName = UUID.randomUUID().toString();
        
        try {
            // 4. 파일 물리 저장
            file.transferTo(new File(dir, saveName));
            // 5. DB 저장용 정보 세팅
            AttachentsDTO dto = new AttachentsDTO();
            dto.setRefId(refid);
            dto.setRefType(refType);
            dto.setFileType(fileType);
            dto.setFileName(originalName);
            dto.setFilePath(dir.getAbsolutePath());
            dto.setSaveName(saveName);
            return dto;
        } catch (IOException e) {
            throw new RuntimeException("파일 저장 실패", e);
        }
	}
}
