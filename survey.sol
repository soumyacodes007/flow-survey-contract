// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Survey {
    mapping(uint256 => mapping(address => bool)) public idToParticipant;
    mapping(uint256 => mapping(address => string)) public participantResponses;
    address[] public allParticipants;
    string[] public questions;
    uint256 public totalParticipants = 0;
    address public owner;
    mapping(uint256 => string) public idToQuestion;
    mapping(uint256 => string[]) public idToResponses;
    mapping(uint256 => address[]) public questionParticipants;
    
    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not the contract owner");
        _;
    }

    function createSurvey(string memory question) external onlyOwner returns (uint256) {
        uint256 questionId = random(10000);
        
        // Ensure unique ID
        while (bytes(idToQuestion[questionId]).length != 0) {
            questionId = random(10000);
        }
        
        questions.push(question);
        idToQuestion[questionId] = question;
        return questionId;
    }

    function participate(string memory response, uint256 _questionId) external {
        require(bytes(idToQuestion[_questionId]).length != 0, "Question does not exist");
        require(!idToParticipant[_questionId][msg.sender], "Already participated in this survey");
        
        idToParticipant[_questionId][msg.sender] = true;
        participantResponses[_questionId][msg.sender] = response;
        idToResponses[_questionId].push(response);
        questionParticipants[_questionId].push(msg.sender);
        
        // Add to global participants list only if first time
        bool isNewParticipant = true;
        for (uint256 i = 0; i < allParticipants.length; i++) {
            if (allParticipants[i] == msg.sender) {
                isNewParticipant = false;
                break;
            }
        }
        if (isNewParticipant) {
            allParticipants.push(msg.sender);
            totalParticipants++;
        }
    }

    function getQuestions() external view returns (string[] memory) {
        return questions;
    }

    function getAllParticipants() external view onlyOwner returns (address[] memory) {
        return allParticipants;
    }

    function getQuestionParticipants(uint256 _questionId) external view onlyOwner returns (address[] memory) {
        return questionParticipants[_questionId];
    }

    function getAllResponsesForQuestion(uint256 _questionId) external view onlyOwner returns (string[] memory) {
        return idToResponses[_questionId];
    }

    function getResponseOfParticipant(address participant, uint256 _questionId) external view onlyOwner returns (string memory) {
        require(idToParticipant[_questionId][participant], "Participant has not responded to this question");
        return participantResponses[_questionId][participant];
    }

    function getQuestionById(uint256 _questionId) external view returns (string memory) {
        return idToQuestion[_questionId];
    }

    function getParticipantCount(uint256 _questionId) external view returns (uint256) {
        return questionParticipants[_questionId].length;
    }

    function random(uint256 max) internal view returns (uint256) {
        return uint256(
            keccak256(
                abi.encodePacked(
                    block.timestamp,
                    
                    msg.sender,
                    totalParticipants
                )
            )
        ) % max;
    }
}