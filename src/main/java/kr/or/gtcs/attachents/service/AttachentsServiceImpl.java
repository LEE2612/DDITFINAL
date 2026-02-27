package kr.or.gtcs.attachents.service;

import java.io.File;
import java.util.HashMap;
import java.util.Map;

import org.springframework.core.io.Resource;
import org.springframework.core.io.FileSystemResource;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import kr.or.gtcs.attachents.mapper.AttachentsMapper;
import kr.or.gtcs.dto.AttachentsDTO;
import kr.or.gtcs.util.FileUtils;
import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class AttachentsServiceImpl implements AttachentsService{
	
	private final AttachentsMapper mapper;
	private final FileUtils fileUtil;
	
	@Override
	public Map<String, Object> getFile(String fileId) {
		
        AttachentsDTO dto = mapper.selectAttachents(fileId);
        if (dto == null) throw new RuntimeException("파일 정보 없음");
        
        System.out.println(dto.toString());
        
        File file = new File(dto.getFilePath(), dto.getSaveName());
        Resource resource = new FileSystemResource(file);

        if (!resource.exists()) throw new RuntimeException("실제 파일이 서버에 없음");

        Map<String, Object> resultMap = new HashMap<>();
        resultMap.put("resource", resource);
        resultMap.put("dto", dto); // 원본 파일명 등이 들어있음
        
        return resultMap;
	}

	@Override
	public void uploadMultipleFiles(String refId, String refType, Map<String, MultipartFile> fileMap) {
		fileMap.forEach((fileType, file) -> {
			
            if (file != null && !file.isEmpty()) {
                
                AttachentsDTO deleteInfo = new AttachentsDTO();
                deleteInfo.setRefId(refId);
                deleteInfo.setFileType(fileType);
                mapper.deleteAttachents(deleteInfo);

                AttachentsDTO newInfo = fileUtil.uploadFile(refId, refType, fileType, file);
                if (newInfo != null) {
                	mapper.insertAttachents(newInfo);
                }
            }
        });
	}

	@Override
	public void deleteFile(String fileId) {
		AttachentsDTO deleteInfo = new AttachentsDTO();
		deleteInfo.setFileId(fileId);
		mapper.deleteAttachents(deleteInfo);
	}
}
