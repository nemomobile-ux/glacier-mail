// SPDX-License-Identifier: Apache-2.0
// Fills the mail store of the test home folder: one account with an inbox of four messages. No server is involved.

#include <QCoreApplication>
#include <QDateTime>

#include <qmailaccount.h>
#include <qmailaccountconfiguration.h>
#include <qmailfolder.h>
#include <qmailmessage.h>
#include <qmailstore.h>

static QMailMessage newMessage(const QMailAccount& account, const QMailFolderId& folder, const QString& from,
    const QString& subject, int minutesAgo, bool read)
{
    QMailMessage message;
    message.setMessageType(QMailMessage::Email);
    message.setParentAccountId(account.id());
    message.setParentFolderId(folder);
    message.setFrom(QMailAddress(from));
    message.setTo(account.fromAddress());
    message.setSubject(subject);
    QDateTime date = QDateTime::currentDateTime().addSecs(-60 * minutesAgo);
    message.setDate(QMailTimeStamp(date));
    message.setReceivedDate(QMailTimeStamp(date));
    message.setStatus(QMailMessage::Incoming | QMailMessage::ContentAvailable, true);
    message.setStatus(QMailMessage::Read, read);
    message.setServerUid(subject);
    return message;
}

static bool addPlainMessage(QMailMessage message, const QString& body)
{
    message.setBody(QMailMessageBody::fromData(body, QMailMessageContentType("text/plain; charset=UTF-8"),
        QMailMessageBody::EightBit));
    return QMailStore::instance()->addMessage(&message);
}

// Most mail has a plain and an HTML part
static bool addAlternativeMessage(QMailMessage message, const QString& plain, const QString& html)
{
    message.setMultipartType(QMailMessagePartContainer::MultipartAlternative);
    QMailMessageContentDisposition inlineDisposition(QMailMessageContentDisposition::Inline);
    message.appendPart(QMailMessagePart::fromData(plain, inlineDisposition,
        QMailMessageContentType("text/plain; charset=UTF-8"), QMailMessageBody::EightBit));
    message.appendPart(QMailMessagePart::fromData(html, inlineDisposition,
        QMailMessageContentType("text/html; charset=UTF-8"), QMailMessageBody::EightBit));
    return QMailStore::instance()->addMessage(&message);
}

int main(int argc, char** argv)
{
    QCoreApplication app(argc, argv);
    QMailStore* store = QMailStore::instance();

    QMailAccount account;
    account.setName("Example");
    account.setMessageType(QMailMessage::Email);
    account.setFromAddress(QMailAddress("Ada Lovelace", "ada@example.org"));
    account.setStatus(QMailAccount::Enabled | QMailAccount::CanRetrieve | QMailAccount::CanTransmit, true);
    QMailAccountConfiguration config;
    if (!store->addAccount(&account, &config)) {
        qCritical() << "Cannot add the account";
        return 1;
    }

    QMailFolder inbox("INBOX", QMailFolderId(), account.id());
    inbox.setDisplayName("Inbox");
    if (!store->addFolder(&inbox)) {
        qCritical() << "Cannot add the inbox";
        return 1;
    }
    account.setStandardFolder(QMailFolder::InboxFolder, inbox.id());
    store->updateAccount(&account);

    QMailFolderId folder = inbox.id();
    bool added = addPlainMessage(newMessage(account, folder, "Charles Babbage <charles@example.org>",
                                     "Analytical Engine", 300, true),
                     "The punched cards arrived today.\nCome and see them.")
        && addPlainMessage(newMessage(account, folder, "Mary Somerville <mary@example.org>", "Lecture on Thursday",
                               60, false),
            "The lecture starts at seven.")
        && addPlainMessage(newMessage(account, folder, "Lord Byron <byron@example.org>", "Příliš žluťoučký kůň", 15,
                               false),
            "Úpěl ďábelské ódy.")
        && addAlternativeMessage(newMessage(account, folder, "Augustus De Morgan <augustus@example.org>",
                                     "Notes on the engine", 5, false),
            "Your notes are excellent.", "<p>Your notes are <b>excellent</b>.</p>");
    if (!added) {
        qCritical() << "Cannot add the messages";
        return 1;
    }
    return 0;
}
